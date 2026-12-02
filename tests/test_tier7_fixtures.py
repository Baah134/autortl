"""Tier7 optimisation fixtures: metadata, design/reference agreement, mutants, recorded evidence.

No Vivado, simulator or model call. The Vivado-side evidence (qualification and
PPA) is recorded in each entry's qualification/ folder by
curriculum/tier7/qualify_tier7.py and the harness synthesis flow; these tests
check that the record still matches the files and that each entry's pass
criteria separate its first design from its known-better reference.
"""
import hashlib
import json
from pathlib import Path

import pytest
import yaml

from autortl.config import RunConfig
from autortl.static_checks import check
from autortl.verilog_interface import infer_module, module_declared_latency
from curriculum import runner
from tests.helpers import load_module, tier_entry_dirs

TIER7 = Path(__file__).resolve().parents[1] / "curriculum" / "tier7"
ENTRIES = ["bin2bcd14_opt", "delay512_opt", "dot4_retime_opt", "mac_dsp_opt"]


def qualifier():
    return load_module(TIER7 / "qualify_tier7.py", "qualify_tier7")


def load(name):
    entry = TIER7 / name
    meta = yaml.safe_load((entry / "meta.yaml").read_text(encoding="utf-8"))
    design = (entry / meta["design"]).read_text(encoding="utf-8")
    reference = (entry / "qualification" / "reference.v").read_text(encoding="utf-8")
    return entry, meta, design, reference


def sha(text):
    return hashlib.sha256(text.replace("\r\n", "\n").encode("utf-8")).hexdigest()


def test_tier7_contains_exactly_the_four_optimisation_entries():
    assert [p.name for p in tier_entry_dirs(TIER7)] == ENTRIES


@pytest.mark.parametrize("name", ENTRIES)
def test_metadata_maps_to_a_valid_optimize_config(name):
    entry, meta, *_ = load(name)
    assert runner._metadata(entry) == meta
    assert meta["mode"] == "optimize" and meta["top"] + "_opt" == name
    assert meta["implementation"] == "out_of_context"
    assert meta["pass_criteria"]["timing_met"] is True
    config = RunConfig(mode="optimize", top_module=meta["top"], design_path=entry / meta["design"],
                       testbench_path=entry / meta["tb"], objective=meta["objective"],
                       target_freq_mhz=meta["target_freq_mhz"], max_iterations=meta["iterations"],
                       implementation=meta["implementation"])
    config.validate()


@pytest.mark.parametrize("name", ENTRIES)
def test_design_and_reference_share_ports_and_latency(name):
    _, meta, design, reference = load(name)
    for source in (design, reference):
        assert check(source).passed
    ports = lambda src: [(p.name, p.direction, p.width) for p in infer_module(src, meta["top"]).ports]
    assert ports(design) == ports(reference)
    latency = module_declared_latency(design, meta["top"])
    assert latency is not None and latency == module_declared_latency(reference, meta["top"])


@pytest.mark.parametrize("name", ENTRIES)
def test_mutants_are_single_site_faults_of_the_design(name):
    tb, top, cases = qualifier().load_entry(TIER7 / name)
    assert top == load(name)[1]["top"] + "_tb"
    assert [c["name"] for c in cases[:2]] == ["design", "reference"]
    assert all(c["expect_pass"] for c in cases[:2]) and not any(c["expect_pass"] for c in cases[2:])
    assert len(cases) >= 8  # two controls and at least six mutants


@pytest.mark.parametrize("name", ENTRIES)
def test_recorded_qualification_matches_the_current_files(name):
    entry, meta, *_ = load(name)
    record = json.loads((entry / "qualification" / "qualification.json").read_text(encoding="utf-8"))
    tb_text = (entry / meta["tb"]).read_text(encoding="utf-8")
    assert record["qualified"] is True and record["testbench_sha256"] == sha(tb_text)
    _, _, cases = qualifier().load_entry(entry)
    assert [r["case"] for r in record["runs"]] == [c["name"] for c in cases]
    for run, case in zip(record["runs"], cases):
        assert run["as_required"] is True and run["source_sha256"] == sha(case["source"])


@pytest.mark.parametrize("name", ENTRIES)
def test_pass_criteria_reject_the_design_and_accept_the_reference(name):
    entry, meta, *_ = load(name)
    ppa = json.loads((entry / "qualification" / "ppa.json").read_text(encoding="utf-8"))
    assert ppa["target_freq_mhz"] == meta["target_freq_mhz"]

    def accepted(m):
        criteria = meta["pass_criteria"]
        return (m["timing_met"] is True and m["wns_ns"] >= 0 and m["whs_ns"] >= 0
                and m["lut_used"] <= criteria.get("max_luts", m["lut_used"])
                and m["ff_used"] <= criteria.get("max_ffs", m["ff_used"]))

    assert not accepted(ppa["design"])
    assert accepted(ppa["reference"])
