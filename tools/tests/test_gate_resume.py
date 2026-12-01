"""tier0_gate --resume continues a no-verdict campaign in place (quota_stop_reruns_finished_entries)."""
import json

import pytest

from tools import tier0_gate as gate

NAME = "rehold-t0-01"


@pytest.fixture
def campaign(tmp_path, monkeypatch):
    logs = tmp_path / "logs"
    (logs / NAME / "tier0_abc").mkdir(parents=True)
    (logs / f"{NAME}-source-freeze.json").write_text(json.dumps({"autortl/fsm.py": "a" * 64}))
    (logs / f"{NAME}-tests.json").write_text(json.dumps({"exit_code": 0, "source_unchanged": True}))
    (logs / f"{NAME}-prelaunch.json").write_text(json.dumps({"tier": 0, "command": ["py", "run.py", "bench"]}))
    (logs / f"{NAME}-launch-result.json").write_text(json.dumps({"exit_code": 3}))
    (tmp_path / "curriculum").mkdir()
    (tmp_path / "curriculum" / "results.jsonl").write_text("")
    monkeypatch.setattr(gate, "ROOT", tmp_path)
    monkeypatch.setattr(gate, "identities", lambda root=None: {"autortl/fsm.py": "a" * 64})
    monkeypatch.setattr(gate, "preflight", lambda *a, **k: None)
    monkeypatch.setattr(gate.subprocess, "check_output", lambda *a, **k: "abc123\n")
    calls = []
    monkeypatch.setattr(gate.subprocess, "call", lambda cmd, cwd=None: calls.append(cmd) or 0)
    return logs, calls


def test_resume_runs_the_frozen_command_on_the_same_campaign_folder(campaign):
    logs, calls = campaign
    assert gate.main(["--name", NAME, "--resume"]) == 0
    assert calls == [["py", "run.py", "bench", "--resume", str(logs / NAME / "tier0_abc")]]
    record = json.loads((logs / f"{NAME}-resume-1.json").read_text())
    assert record["resume"] == 1 and record["previous_launch_exit"] == 3
    assert json.loads((logs / f"{NAME}-launch-result-resume-1.json").read_text())["exit_code"] == 0
    assert json.loads((logs / f"{NAME}-launch-result.json").read_text())["exit_code"] == 3  # never overwritten


def test_a_second_resume_is_numbered_after_the_first(campaign, monkeypatch):
    logs, calls = campaign
    monkeypatch.setattr(gate.subprocess, "call", lambda cmd, cwd=None: calls.append(cmd) or 3)
    assert gate.main(["--name", NAME, "--resume"]) == 3
    assert gate.main(["--name", NAME, "--resume"]) == 3
    assert (logs / f"{NAME}-launch-result-resume-2.json").is_file() and len(calls) == 2


def test_resume_refuses_a_campaign_whose_last_launch_had_a_verdict(campaign):
    logs, calls = campaign
    (logs / f"{NAME}-launch-result.json").write_text(json.dumps({"exit_code": 1}))
    with pytest.raises(SystemExit, match="not an infrastructure no-verdict"):
        gate.main(["--name", NAME, "--resume"])
    assert calls == []


def test_resume_refuses_changed_source(campaign, monkeypatch):
    _, calls = campaign
    monkeypatch.setattr(gate, "identities", lambda root=None: {"autortl/fsm.py": "b" * 64})
    with pytest.raises(SystemExit, match="source changed"):
        gate.main(["--name", NAME, "--resume"])
    assert calls == []


def test_resume_refuses_a_campaign_that_never_launched(campaign):
    logs, _ = campaign
    (logs / f"{NAME}-prelaunch.json").unlink()
    with pytest.raises(SystemExit, match="never launched"):
        gate.main(["--name", NAME, "--resume"])


def test_resume_accepts_a_killed_launch_with_no_result(campaign):
    logs, calls = campaign
    (logs / f"{NAME}-launch-result.json").unlink()
    assert gate.main(["--name", NAME, "--resume"]) == 0 and len(calls) == 1


def test_resume_refuses_another_tier(campaign):
    with pytest.raises(SystemExit, match="tier 0 campaign"):
        gate.main(["--name", NAME, "--resume", "--tier", "1"])
