"""run.py doctor: an environment check that never runs a design or a model."""
from autortl import doctor
import run


def fake_env(monkeypatch, *, tools=True, codex=True, logged_in=True):
    monkeypatch.setattr(doctor.shutil, "which", lambda name: f"/bin/{name}" if (
        (tools and name.split(".")[0] in doctor.TOOLS) or (codex and name == "codex")) else None)
    monkeypatch.delenv("AUTORTL_CODEX_BIN", raising=False)

    def probe(cmd, timeout=60):
        if cmd[-1] == "--version" and "xvlog" in cmd[0]:
            return 0, "Vivado Simulator v2025.2"
        if cmd[-1] == "--version":
            return 0, "codex-cli 1.0"
        if cmd[-2:] == ["login", "status"]:
            return (0, "Logged in using ChatGPT") if logged_in else (1, "Not logged in")
        raise AssertionError(f"unexpected command {cmd}")

    monkeypatch.setattr(doctor, "_probe", probe)


def by_name(checks):
    return {c.name: c for c in checks}


def test_ready_machine_passes(monkeypatch, tmp_path, capsys):
    fake_env(monkeypatch)
    assert doctor.main({}, tmp_path) == 0
    assert "ready: every required check passed" in capsys.readouterr().out


def test_missing_vivado_names_the_flag_to_pass(monkeypatch, tmp_path):
    fake_env(monkeypatch, tools=False)
    checks = by_name(doctor.run_checks({}, tmp_path))
    assert checks["xvlog"].status == "MISSING" and "--xvlog" in checks["xvlog"].fix
    assert doctor.main({}, tmp_path) == 1


def test_missing_login_is_reported_with_the_fix(monkeypatch, tmp_path):
    fake_env(monkeypatch, logged_in=False)
    checks = by_name(doctor.run_checks({}, tmp_path))
    assert checks["codex login"].status == "MISSING" and "codex login" in checks["codex login"].fix


def test_explicit_tool_paths_are_used(monkeypatch, tmp_path):
    fake_env(monkeypatch, tools=False)
    paths = {}
    for name in doctor.TOOLS:
        path = tmp_path / f"{name}.bat"
        path.write_text("")
        paths[name] = str(path)
    checks = by_name(doctor.run_checks(paths, tmp_path))
    assert all(checks[name].status == "OK" for name in doctor.TOOLS)


def test_cli_dispatches_without_building_an_orchestrator(monkeypatch, tmp_path):
    seen = {}
    monkeypatch.setattr(doctor, "main", lambda paths, root: seen.update(paths=paths) or 0)
    monkeypatch.setattr(run, "Orchestrator", lambda *a, **k: (_ for _ in ()).throw(AssertionError("no run")))
    assert run.main(["doctor", "--xvlog", "X"]) == 0
    assert seen["paths"]["xvlog"] == "X"


def test_openai_backend_is_an_optional_warning_when_unset(monkeypatch, tmp_path, capsys):
    fake_env(monkeypatch)
    monkeypatch.delenv("AUTORTL_OPENAI_API_KEY", raising=False)
    check = by_name(doctor.run_checks({}, tmp_path))["openai"]
    assert check.status == "WARN" and not check.required and "AUTORTL_OPENAI_API_KEY" in check.fix
    assert doctor.main({}, tmp_path) == 0


def test_openai_key_presence_is_reported_without_its_value(monkeypatch, tmp_path, capsys):
    fake_env(monkeypatch)
    monkeypatch.setenv("AUTORTL_OPENAI_API_KEY", "sk-doctor-secret-value")
    monkeypatch.setenv("AUTORTL_OPENAI_BASE_URL", "http://user:hunter2pass@127.0.0.1:11434/v1?k=q")
    monkeypatch.setenv("AUTORTL_OPENAI_MODEL", "llama3.1")
    check = by_name(doctor.run_checks({}, tmp_path))["openai"]
    assert check.status == "OK" and "is set" in check.detail and "127.0.0.1" in check.detail
    assert doctor.main({}, tmp_path) == 0
    out = capsys.readouterr().out
    assert "sk-doctor-secret-value" not in out and "hunter2pass" not in out


def test_path_length_warns_when_maxpath_leaves_no_room(tmp_path):
    # The release re-hold ran from an 82-character root and its deepest xelab object path hit 260.
    long_root = tmp_path / ("d" * max(1, 82 - len(str(tmp_path.resolve())) - 1))
    long_root.mkdir()
    check = doctor.path_length_check(long_root, windows=True)
    assert check.status == "WARN" and not check.required
    assert "43-3409" in check.detail and "worktree" in check.fix


def test_path_length_ok_for_short_root_and_off_windows(tmp_path):
    short = doctor.path_length_check("C:/w", windows=True)
    assert short.status == "OK"
    assert doctor.path_length_check(tmp_path / ("d" * 200), windows=False).status == "OK"


def test_path_length_check_never_blocks_readiness(monkeypatch, tmp_path):
    fake_env(monkeypatch)
    monkeypatch.setattr(doctor, "path_length_check", lambda root: doctor.Check(
        "path length", "WARN", "too long", "shorten", required=False))
    assert doctor.main({}, tmp_path) == 0
