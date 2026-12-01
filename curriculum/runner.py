"""Measured curriculum runs and promotion of matching, consecutive cohorts."""
from __future__ import annotations
from concurrent.futures import ProcessPoolExecutor, as_completed
from concurrent.futures.process import BrokenProcessPool
from dataclasses import asdict
from datetime import datetime, timezone
import hashlib
import json
import math
import os
import re
from pathlib import Path
import tempfile
import time
import yaml
from autortl.config import IMPLEMENTATIONS, RunConfig
from autortl.fsm import Orchestrator
from autortl.metrics_gate import validate, MetricsGateError
from autortl.report_parser import VivadoMetrics
from autortl.state import CheckpointLockedError, atomic_write_text
from autortl.fileio import file_sha256, read_json

ROOT = Path(__file__).resolve().parent
RESULTS = ROOT / "results.jsonl"
OVERRIDES = {"proposal_feedback", "vivado_bin", "xvlog_bin", "xelab_bin", "xsim_bin", "target_part",
             "target_freq_mhz", "objective", "max_iterations", "best_of_n",
             "max_llm_calls", "max_vivado_minutes", "max_wall_minutes", "max_infra_retries", "model"}
EXECUTOR = ProcessPoolExecutor  # for --jobs > 1; separate processes keep per-tool timing apart
STALE_LOCK_SECONDS = 600
# meta.yaml `budgets` keys and the run settings they set for that entry only
# (entry_budgets_ignored_by_bench).
ENTRY_BUDGETS = {"model_calls": "max_llm_calls", "tool_minutes": "max_vivado_minutes",
                 "wall_minutes": "max_wall_minutes"}


def entry_settings(meta) -> dict:
    """Run settings an entry declares for itself in meta.yaml (already validated).

    They win over the bench's tier-wide values, which apply only to entries that
    declare none (gate_frequency_overrides_entry_meta, entry_budgets_ignored_by_bench).
    """
    settings = {}
    if "target_freq_mhz" in meta:
        settings["target_freq_mhz"] = float(meta["target_freq_mhz"])
    for key, value in (meta.get("budgets") or {}).items():
        settings[ENTRY_BUDGETS[key]] = value if key == "model_calls" else float(value)
    return settings


def _run_entry(cfg, run_dir):
    """Run one entry; an exception becomes an "exception" summary, as before."""
    try:
        return Orchestrator(cfg, run_dir=run_dir).run()
    except CheckpointLockedError as exc:
        # Infrastructure: the run resumes from its last checkpoint (infra_outcomes_missing_failure_kind).
        return {"status": "infra_blocked", "failure_kind": "infra", "error": str(exc)[:500],
                "run_dir": str(run_dir)}
    except Exception as exc:
        return {"status": "exception", "error": type(exc).__name__ + ": " + str(exc)[:500],
                "run_dir": str(run_dir)}


def _hash(path):
    return file_sha256(path)


def _runtime_identity(run_dir):
    """Read evidence frozen by Orchestrator, without guessing the CLI model."""
    path = run_dir / "runtime.json"
    try:
        runtime = read_json(path)
        if not isinstance(runtime, dict) or runtime.get("schema_version") != 1:
            raise ValueError("unsupported runtime manifest")
        implementation = runtime.get("implementation")
        if (not isinstance(implementation, dict) or "autortl/fsm.py" not in implementation
                or any(not isinstance(name, str) or not isinstance(digest, str)
                       or re.fullmatch(r"[0-9a-f]{64}", digest) is None
                       for name, digest in implementation.items())):
            raise ValueError("missing or invalid frozen implementation hashes")
        if not isinstance(runtime.get("python"), str) or not runtime["python"].strip():
            raise ValueError("missing frozen Python identity")
        tools = runtime.get("tools")
        if not isinstance(tools, dict) or set(tools) != {"vivado_bin", "xvlog_bin", "xelab_bin", "xsim_bin"}:
            raise ValueError("missing frozen tool identity")
        for tool in tools.values():
            if not isinstance(tool, dict) or set(tool) != {"path", "sha256"}:
                raise ValueError("invalid frozen tool identity")
            if not isinstance(tool["path"], str) or not tool["path"]:
                raise ValueError("missing frozen tool path")
            if tool["sha256"] is None:
                raise ValueError("unavailable frozen tool hash")
            if not isinstance(tool["sha256"], str) or re.fullmatch(r"[0-9a-f]{64}", tool["sha256"]) is None:
                raise ValueError("invalid frozen tool hash")
        digest = hashlib.sha256(json.dumps(runtime, sort_keys=True, separators=(",", ":")).encode()).hexdigest()
        return {"status": "known", "sha256": digest, "manifest_sha256": _hash(path),
                "model_identity": None, "model_identity_status": "unobserved_cli_default"}
    except (OSError, ValueError, TypeError) as exc:
        return {"status": "unknown", "sha256": None, "reason": str(exc)[:300],
                "model_identity": None, "model_identity_status": "unobserved_cli_default"}


def _accepted(summary, criteria):
    if summary.get("status") == "target_infeasible":
        # io_overutilization_sent_to_fixer: deterministic for the entry's configuration
        # (top ports, part, implementation flow), so a FAIL of that configuration with
        # this reason; not infrastructure (no verdict) and not a model failure.
        capacity = summary.get("target_capacity") or {}
        return False, (f"target_infeasible: the entry configuration does not fit the target "
                       f"({capacity.get('io_ports')} I/O ports, {capacity.get('available_user_io')} "
                       f"available user I/O on {capacity.get('part')}); not a model or infrastructure outcome")
    if summary.get("status") != "done":
        return False, "run did not complete successfully"
    try:
        m = VivadoMetrics.from_dict(summary.get("best_metrics", {}))
        validate(m, synthesis_ran=True)
        if m.sim_passed is not True or m.sim_error or m.synth_error:
            return False, "mandatory simulation or synthesis evidence failed"
        if m.timing_met is not True or m.wns_ns < 0 or m.whs_ns < 0:
            return False, "timing closure failed"
        for limit, field in (("max_luts", "lut_used"), ("max_ffs", "ff_used")):
            if limit in criteria and getattr(m, field) > criteria[limit]:
                return False, limit + " exceeded"
    except (TypeError, ValueError, AttributeError, MetricsGateError) as exc:
        return False, "invalid metrics: " + str(exc)[:300]
    return True, "mandatory gates passed"


def _metadata(entry):
    meta = yaml.safe_load((entry / "meta.yaml").read_text(encoding="utf-8"))
    if not isinstance(meta, dict):
        raise ValueError(f"{entry.name}: metadata must be an object")
    mode = meta.get("mode", "optimize")
    required = ("design", "tb", "top") if mode == "optimize" else ("spec",)
    if mode not in ("build", "optimize") or any(not meta.get(key) for key in required):
        raise ValueError(f"{entry.name}: invalid mode or missing required metadata")
    if "generate_golden" in meta:
        if type(meta["generate_golden"]) is not bool:
            raise ValueError(f"{entry.name}: generate_golden must be boolean")
        if meta["generate_golden"] and mode != "build":
            raise ValueError(f"{entry.name}: generate_golden=True requires build mode")
    if "synthesis_timeout_minutes" in meta and (type(meta["synthesis_timeout_minutes"]) not in (int, float)
                                                or not 1 <= meta["synthesis_timeout_minutes"] <= 240):
        raise ValueError(f"{entry.name}: synthesis_timeout_minutes must be between 1 and 240")
    if "target_freq_mhz" in meta and (type(meta["target_freq_mhz"]) not in (int, float)
                                      or not math.isfinite(meta["target_freq_mhz"]) or meta["target_freq_mhz"] <= 0):
        raise ValueError(f"{entry.name}: target_freq_mhz must be a positive number")
    if "explore_budgets" in meta:
        raise ValueError(f"{entry.name}: explore_budgets was renamed budgets")
    if "budgets" in meta:
        budgets = meta["budgets"]
        if not isinstance(budgets, dict) or not budgets or set(budgets) - set(ENTRY_BUDGETS):
            raise ValueError(f"{entry.name}: budgets may set only " + ", ".join(ENTRY_BUDGETS))
        for key, value in budgets.items():
            integer = key == "model_calls"
            if (type(value) not in ((int,) if integer else (int, float)) or not math.isfinite(value)
                    or value <= 0):
                raise ValueError(f"{entry.name}: budgets.{key} must be a positive "
                                 + ("integer" if integer else "number"))
    if "implementation" in meta and meta["implementation"] not in IMPLEMENTATIONS:
        raise ValueError(f"{entry.name}: implementation must be one of: " + ", ".join(IMPLEMENTATIONS))
    for name in ("design", "tb", "spec"):
        if name in meta:
            if not isinstance(meta[name], str):
                raise ValueError(f"{entry.name}: {name} must name a file")
            path = (entry / meta[name]).resolve()
            if not path.is_relative_to(entry.resolve()) or not path.is_file():
                raise ValueError(f"{entry.name}: {name} missing or outside entry directory")
    criteria = meta.get("pass_criteria", {})
    if not isinstance(criteria, dict) or set(criteria) - {"max_luts", "max_ffs", "timing_met"}:
        raise ValueError(f"{entry.name}: unsupported pass criteria")
    for name in ("max_luts", "max_ffs"):
        if name in criteria and (type(criteria[name]) is not int or criteria[name] < 0):
            raise ValueError(f"{entry.name}: invalid resource limit")
    if "timing_met" in criteria and criteria["timing_met"] is not True:
        raise ValueError(f"{entry.name}: mandatory timing gate cannot be disabled")
    return meta


class HistoryConflictError(RuntimeError):
    """Another bench changed the curriculum history during this campaign."""


def _history_bytes() -> bytes:
    return RESULTS.read_bytes() if RESULTS.exists() else b""


def _grew_by_other_tiers(expected: bytes, current: bytes, tier: int) -> bool:
    """True if current is expected plus whole records of tiers other than tier.

    Governance for a tier reads only that tier's earlier records, so a history
    that only grew, by records of other tiers, is still the history this
    campaign was governed against (cross_tier_benches_serialized).
    """
    if not current.startswith(expected):
        return False  # rewritten, truncated or edited: not the history we read
    appended = current[len(expected):]
    if not appended:
        return True
    if expected and not expected.endswith(b"\n"):
        return False  # the boundary is mid-line, so the appended records are unclear
    try:
        records = _parse_history(appended.decode("utf-8"))
    except ValueError:
        return False
    return all(r["tier"] != tier for r in records)


def _take_lock(lock: Path) -> None:
    """Create the lock exclusively and record this process as its owner."""
    fd = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
    try:
        os.write(fd, str(os.getpid()).encode("ascii"))
    finally:
        os.close(fd)


def _lock_owner(lock: Path) -> int | None:
    """The process ID a lock records, or None when it records none readable."""
    try:
        text = lock.read_bytes()[:32].decode("ascii").strip()
    except (OSError, UnicodeDecodeError):
        return None
    if not re.fullmatch(r"[1-9][0-9]{0,9}", text) or int(text) >= 2 ** 31:
        return None
    return int(text)


def _process_running(pid: int) -> bool:
    """False only when pid is known not to be running; never signals the process.

    Windows: OpenProcess plus GetExitCodeProcess (os.kill would terminate it).
    Elsewhere: kill(pid, 0), which only checks. Any doubt counts as running,
    so an unclear lock falls back to the age rule.
    """
    if pid == os.getpid():
        return True
    if os.name == "nt":
        import ctypes
        from ctypes import wintypes
        kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
        kernel32.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
        kernel32.OpenProcess.restype = wintypes.HANDLE
        kernel32.GetExitCodeProcess.argtypes = [wintypes.HANDLE, ctypes.POINTER(wintypes.DWORD)]
        kernel32.GetExitCodeProcess.restype = wintypes.BOOL
        kernel32.CloseHandle.argtypes = [wintypes.HANDLE]
        kernel32.CloseHandle.restype = wintypes.BOOL
        handle = kernel32.OpenProcess(0x1000, False, pid)  # PROCESS_QUERY_LIMITED_INFORMATION
        if not handle:
            return ctypes.get_last_error() != 87  # ERROR_INVALID_PARAMETER: no such process
        try:
            code = wintypes.DWORD()
            if not kernel32.GetExitCodeProcess(handle, ctypes.byref(code)):
                return True
            return code.value == 259  # STILL_ACTIVE
        finally:
            kernel32.CloseHandle(handle)
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except OSError:
        return True
    return True


def _commit_history(expected: bytes, record) -> None:
    """Append record only if the history is unchanged for this record's tier.

    Benches read the history when they start and write it when they end, so
    two at once could drop one record (concurrent_bench_drops_history). A short
    exclusive lock covers the compare and the write; a conflict fails closed and
    leaves this campaign's record in its own summary.json. Records of other
    tiers appended meanwhile are kept and are no conflict
    (cross_tier_benches_serialized); the earlier bytes are never re-serialized.
    """
    lock = RESULTS.with_name(RESULTS.name + ".lock")
    try:
        _take_lock(lock)
    except FileExistsError as exc:
        # The locked section takes milliseconds; a lock whose owner is gone
        # (dead_bench_lock_blocks_until_stale) or an old one without a readable
        # owner was left by a crashed bench (stale_history_lock_blocks_benches)
        # and is replaced once.
        try:
            age = time.time() - lock.stat().st_mtime
        except OSError:
            age = 0
        owner = _lock_owner(lock)
        if owner is not None and not _process_running(owner):
            print(f"[bench] replacing a history lock left by process {owner}, which is no longer running")
        elif age > STALE_LOCK_SECONDS:
            print(f"[bench] replacing a stale history lock ({age / 60:.0f} minutes old)")
        else:
            raise HistoryConflictError(f"{lock} exists: another bench is writing the history") from exc
        lock.unlink(missing_ok=True)
        try:
            _take_lock(lock)
        except FileExistsError as again:
            raise HistoryConflictError(f"{lock} exists: another bench is writing the history") from again
    try:
        current = _history_bytes()
        if not _grew_by_other_tiers(expected, current, record["tier"]):
            raise HistoryConflictError("curriculum history changed during this campaign; "
                                       "run benches one at a time")
        text = current.decode("utf-8")
        if text and not text.endswith("\n"):
            text += "\n"
        atomic_write_text(RESULTS, text + json.dumps(record, default=str) + "\n")
    finally:
        lock.unlink(missing_ok=True)


def _history():
    if not RESULTS.exists():
        return []
    return _parse_history(RESULTS.read_text(encoding="utf-8"))


def _parse_history(text):
    records = []
    for number, line in enumerate(text.splitlines(), 1):
        if not line.strip():
            continue
        try:
            record = json.loads(line)
            if not isinstance(record, dict) or type(record.get("tier")) is not int:
                raise ValueError("invalid tier")
            if not isinstance(record.get("cohort"), str) or not record["cohort"]:
                raise ValueError("missing cohort")
            if any(type(record.get(key)) is not bool for key in ("qualified", "held", "full_tier")):
                raise ValueError("invalid governance flags")
            if not isinstance(record.get("results"), list) or not record["results"]:
                raise ValueError("missing results")
            for result in record["results"]:
                if not isinstance(result, dict) or not isinstance(result.get("entry"), str) or type(result.get("ok")) is not bool:
                    raise ValueError("invalid entry result")
            if record["held"] and (not record["full_tier"] or not record["qualified"]):
                raise ValueError("invalid held claim")
        except (ValueError, TypeError) as exc:
            raise ValueError(f"Malformed curriculum history at line {number}: {exc}") from exc
        records.append(record)
    return records


def _govern(history, tier, cohort, results, full, provenance_known=True):
    previous_runs = [r for r in history if r.get("tier") == tier]
    held_records = [r for r in previous_runs if full and r.get("full_tier") is True
                    and r.get("cohort") == cohort and r.get("held")]
    protected = {e["entry"] for r in held_records for e in r.get("results", []) if e.get("ok")}
    regressions = sorted(e["entry"] for e in results if not e["ok"] and e["entry"] in protected)
    qualified = provenance_known and bool(results) and sum(e["ok"] for e in results) / len(results) >= 0.8 and not regressions
    streak = 1 if qualified else 0
    if qualified:
        for previous in reversed(previous_runs):
            if (previous.get("cohort") != cohort or not previous.get("qualified")
                    or previous.get("full_tier") is not full):
                break
            streak += 1
    return {"qualified": qualified, "consecutive_qualifying_runs": streak,
            "held_before": bool(held_records), "held": full and streak >= 3,
            "held_regressions": regressions, "full_tier": full}


def _resume_campaign(campaign: Path, inputs: dict) -> tuple[Path, int]:
    """Validate a no-verdict campaign for resuming in place; return it and the resume number.

    quota_stop_reruns_finished_entries: a campaign that ended without a verdict
    (an infrastructure-blocked entry, or a process killed mid-run) continues in
    the same folder. Finished entries return their stored, digest-checked
    summaries and blocked ones continue from their checkpoints, so no entry is
    run twice. Only identical inputs may resume; the orchestrator separately
    refuses a run whose frozen harness changed.
    """
    campaign = campaign.resolve()
    if not campaign.is_dir():
        raise ValueError(f"cannot resume {campaign}: not a campaign folder")
    try:
        frozen = read_json(campaign / "campaign-inputs.json")
    except (OSError, ValueError) as exc:
        raise ValueError(f"cannot resume {campaign}: no readable campaign-inputs.json ({exc})") from exc
    if json.loads(json.dumps(inputs, default=str)) != frozen:
        raise ValueError(f"cannot resume {campaign}: tier, entries, sources, settings or governance "
                         "differ from the campaign's frozen inputs")
    summary_path = campaign / "summary.json"
    if summary_path.exists():
        summary = read_json(summary_path)
        if not summary.get("infra_blocked_entries"):
            raise ValueError(f"cannot resume {campaign}: it already has a verdict")
    resumes = len(list(campaign.glob("summary-before-resume-*.json"))) + 1
    if summary_path.exists():
        summary_path.replace(campaign / f"summary-before-resume-{resumes}.json")
    print(f"[bench] resuming {campaign} (resume {resumes}); finished entries are not rerun", flush=True)
    return campaign, resumes


def run_tier(tier: int, **overrides) -> int:
    """Overrides are per-design budgets. Subsets cannot promote a full tier."""
    if type(tier) is not int or tier < 0:
        raise ValueError("tier must be a nonnegative integer")
    output_root = Path(overrides.pop("output_root", ROOT.parent / "logs" / "curriculum")).resolve()
    selection = overrides.pop("entries", None)
    resume = overrides.pop("resume", None)
    jobs = overrides.pop("jobs", 1)
    if type(jobs) is not int or jobs < 1:
        raise ValueError("jobs must be a positive integer")
    unknown = set(overrides) - OVERRIDES
    if unknown:
        raise ValueError("Unsupported curriculum overrides: " + ", ".join(sorted(unknown)))
    tier_dir = ROOT / f"tier{tier}"
    all_entries = sorted(p for p in tier_dir.iterdir() if p.is_dir() and p.name != "__pycache__") if tier_dir.exists() else []
    if any(not (entry / "meta.yaml").is_file() for entry in all_entries):
        raise ValueError("Curriculum entry directory is missing meta.yaml")
    if selection is not None and (not isinstance(selection, list) or
                                  any(not isinstance(e, str) for e in selection) or
                                  len(selection) != len(set(selection))):
        raise ValueError("Entry selection must be a list of unique names")
    if selection is not None and (not selection or set(selection) - {p.name for p in all_entries}):
        raise ValueError("Unknown or empty curriculum entry selection")
    entries = [p for p in all_entries if selection is None or p.name in selection]
    if not entries:
        print(f"[bench] tier {tier}: no entries")
        return 1
    history_bytes = _history_bytes()
    history = _history()
    governance_sha256 = _hash(Path(__file__).resolve())
    records, cohort_inputs, prepared = [], [], []
    for entry in entries:
        meta = _metadata(entry)
        hashes = {str(p.relative_to(entry)): _hash(p) for p in sorted(entry.rglob("*"))
                  if p.is_file() and "__pycache__" not in p.parts}
        config = {"mode": meta.get("mode", "optimize"), "top_module": meta.get("top", ""),
                  "objective": meta.get("objective", "minimize_luts"),
                  "target_freq_mhz": meta.get("target_freq_mhz", 100.0),
                  "max_iterations": meta.get("iterations", 5),
                  "generate_golden": meta.get("generate_golden", False),
                  # chip_top_flow_for_soc_block: part of the entry configuration and the cohort.
                  "implementation": meta.get("implementation", "chip_top"),
                  "synthesis_timeout_minutes": meta.get("synthesis_timeout_minutes", 15.0)}
        for key, field in (("design", "design_path"), ("tb", "testbench_path"), ("spec", "spec_path")):
            if meta.get(key):
                config[field] = (entry / meta[key]).resolve()
        config.update(overrides)
        # The entry's own frequency and budgets win over the bench's tier-wide values;
        # the effective values are in the snapshot and so in the cohort.
        declared = entry_settings(meta)
        for field, value in declared.items():
            if field in overrides and overrides[field] != value:
                print(f"[bench] {entry.name}: meta.yaml sets {field} = {value}; "
                      f"the bench value {overrides[field]} does not apply to it", flush=True)
        config.update(declared)
        cfg = RunConfig(**config)
        cfg.validate()
        snapshot = json.loads(json.dumps(asdict(cfg), default=str))
        cohort_config = {k: v for k, v in snapshot.items() if k not in
                         {"work_dir", "design_path", "testbench_path", "spec_path"}}
        cohort_inputs.append({"entry": entry.name, "sources": hashes, "config": cohort_config})
        prepared.append((entry, meta, hashes, cfg, snapshot))
    campaign_inputs = {"tier": tier, "full_tier": selection is None, "governance_sha256": governance_sha256,
                       "entries": cohort_inputs}
    if resume is None:
        output_root.mkdir(parents=True, exist_ok=True)
        campaign = Path(tempfile.mkdtemp(prefix=f"tier{tier}_", dir=output_root))
        atomic_write_text(campaign / "campaign-inputs.json", json.dumps(campaign_inputs, indent=2, default=str))
        resumes = 0
    else:
        campaign, resumes = _resume_campaign(Path(resume), campaign_inputs)
    if jobs > 1:
        # Entries are independent runs (own run_dir, budget and journal), so they
        # can run as separate processes; records are still assembled in entry order.
        with EXECUTOR(max_workers=jobs) as pool:
            futures = {pool.submit(_run_entry, cfg, campaign / entry.name): entry.name
                       for entry, _, _, cfg, _ in prepared}
            summaries = {}
            for future in as_completed(futures):
                try:
                    summaries[futures[future]] = future.result()
                except BrokenProcessPool as exc:
                    # dead_worker_pool_recorded_as_fail: a worker killed by the host (a stop,
                    # out of memory) judged nothing, so the campaign gets no verdict.
                    summaries[futures[future]] = {"status": "infra_blocked", "failure_kind": "infra",
                                                  "error": "worker process terminated: " + str(exc)[:400]}
                except BaseException as exc:  # a dead worker process still yields a record
                    summaries[futures[future]] = {"status": "exception", "error": type(exc).__name__ + ": " + str(exc)[:500]}
                print(f"[bench] {futures[future]}: finished ({len(summaries)}/{len(prepared)})", flush=True)
    for entry, meta, hashes, cfg, snapshot in prepared:
        run_dir = campaign / entry.name
        summary = summaries[entry.name] if jobs > 1 else _run_entry(cfg, run_dir)
        if summary.get("status") == "exception":
            ok, reason = False, summary["error"]
        else:
            try:
                ok, reason = _accepted(summary, meta.get("pass_criteria", {}))
            except Exception as exc:
                ok, reason = False, type(exc).__name__ + ": " + str(exc)[:500]
        # Build mode rewrites top_module inside the run, which a worker process keeps to
        # itself, so take it from the summary (parallel_build_winner_digest_lost).
        winner = run_dir / f"{summary.get('top_module') or cfg.top_module}_best.v"
        record = {"entry": entry.name, "ok": ok, "reason": reason,
                  "source_sha256": hashes, "config": snapshot, "summary": summary,
                  "runtime_identity": _runtime_identity(run_dir),
                  "evidence_dir": str(run_dir),
                  "winner_sha256": _hash(winner) if winner.is_file() else None}
        records.append(record)
        atomic_write_text(campaign / "entries.json", json.dumps(records, indent=2, default=str))
        print(f"[bench] {entry.name}: {'PASS' if ok else 'FAIL'} ({reason})", flush=True)
    frozen_identities = [r["runtime_identity"] for r in records]
    governance_unchanged = governance_sha256 == _hash(Path(__file__).resolve())
    known = (governance_unchanged and all(r["status"] == "known" for r in frozen_identities)
             and len({r["sha256"] for r in frozen_identities}) == 1)
    identity = {"schema_version": 1, "status": "known" if known else "unknown",
                "runtime_sha256": frozen_identities[0]["sha256"] if known else None,
                "governance_sha256": governance_sha256,
                "model_identity": None, "model_identity_status": "unobserved_cli_default"}
    requested = {cfg.model for _, _, _, cfg, _ in prepared}
    if len(requested) == 1 and None not in requested:
        # The model the run named for every role; the CLI does not report one back.
        identity.update(model_identity=requested.pop(), model_identity_status="requested")
        for record in records:  # entry_identity_omits_requested_model
            record["runtime_identity"].update(model_identity=identity["model_identity"],
                                              model_identity_status="requested")
        from llm import endpoints
        backend = identity["model_identity"].partition(".")[0]
        try:
            endpoint = endpoints.load().get(backend)
        except endpoints.EndpointError as exc:  # never lose a finished campaign to a bad file
            endpoint = {"unreadable_endpoints_file": str(exc)[:200]}
        if backend == "openai":
            # The built-in backend is configured by environment, so record it here.
            import os
            endpoint = {"kind": "openai", "base_url": os.environ.get("AUTORTL_OPENAI_BASE_URL") or "default",
                        "default_model": os.environ.get("AUTORTL_OPENAI_MODEL") or ""}
        if endpoint is not None:
            # A user endpoint is configuration outside the frozen source; its
            # definition is part of the cohort, so editing it starts a new one.
            identity["model_endpoint_sha256"] = endpoints.digest(endpoint)
    if not known:
        identity["reason"] = ("governance implementation changed during campaign" if not governance_unchanged
                              else "runtime provenance missing, invalid or inconsistent across entries")
    cohort_material = {"entries": cohort_inputs, "runtime_identity": identity}
    cohort = hashlib.sha256(json.dumps(cohort_material, sort_keys=True).encode()).hexdigest()
    governance = _govern(history, tier, cohort, records, selection is None, provenance_known=known)
    rec = {"ts": datetime.now(timezone.utc).isoformat(), "tier": tier, "cohort": cohort,
           "runtime_identity": identity,
           "passed": sum(r["ok"] for r in records), "total": len(records),
           "results": records, "evidence_dir": str(campaign), "resumes": resumes, **governance}
    blocked = sorted(r["entry"] for r in records if r["summary"].get("failure_kind") == "infra"
                     or r["summary"].get("status") in ("infra_blocked", "model_blocked"))
    if blocked:
        # Infrastructure never enters the history (infra_blocked_entry_enters_history):
        # the campaign gets no verdict and its record stays in summary.json.
        rec["infra_blocked_entries"] = blocked
        atomic_write_text(campaign / "summary.json", json.dumps(rec, indent=2, default=str))
        print(f"[bench] tier {tier}: no verdict; infrastructure-blocked: {', '.join(blocked)}; "
              f"record kept in {campaign / 'summary.json'}")
        return 3
    atomic_write_text(campaign / "summary.json", json.dumps(rec, indent=2, default=str))
    try:
        _commit_history(history_bytes, rec)
    except HistoryConflictError as exc:
        # Infrastructure: nothing enters the history; the record stays in summary.json.
        print(f"[bench] history not updated: {exc}; record kept in {campaign / 'summary.json'}")
        return 3
    print(f"[bench] tier {tier}: {rec['passed']}/{rec['total']}; held={rec['held']}; streak={rec['consecutive_qualifying_runs']}")
    return 0 if rec["qualified"] else 1
