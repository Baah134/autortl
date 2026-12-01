# Fixed optimization contract

This contract is rendered by the harness from immutable run evidence. Planner, generator and evaluator cannot amend its requirements.

## Behavioral obligations

The complete resolved typed build specification below is the behavioral authority. Preserve all defined behavior, supported parameter semantics, reset priority, observable cycles, latency, throughput, flags and handshakes. Preserve top ports and parameter defaults. Explicitly unspecified cases remain unspecified: do not impose blanket equality to incidental frozen implementation values in those cases, including invalid output payload when the spec leaves it unspecified. This does not relax specified valid payloads, transfers or cycle behavior. Source hashes identify the measured implementation, not additional semantic obligations. No new pipeline stages, extra cycles, interfaces or invented thresholds.

## Edit boundary

The editable source is one unit holding every generated child module (crc16_stream_core) and the top crc16_stream, children first and top last; no frozen companion is compiled beside it. Only the top crc16_stream carries the interface contract: its name, ports, parameters and defaults, reset, clocking, latency annotation rule and every observable cycle at its ports are fixed. Child module names, ports and boundaries are internal and may change while the top's contract holds. Every candidate must define crc16_stream. Every candidate is verified by the trusted integration testbench below and every other gate. The per-child generated oracles and testbenches verified the baseline children only; they are not evidence for changed children and must not be cited as such. Typed child contracts in the build spec describe the baseline decomposition; their composed behavior at the top's ports remains mandatory. Their latency fields and annotations bind nothing on their own: a child module needs no // @latency annotation, and a missing or changed child annotation is never a failed criterion (evaluator_requires_child_latency_annotation).

## Implementation flow

Mode chip_top, fixed by the harness. Chip-top implementation: the top is the whole FPGA design. Every port bit gets an I/O buffer on a package pin, and data ports have zero input and output delay to clk, so the routed WNS and WHS include pad delay. Utilization includes the I/O buffers.

## Verification gates

The current top has known numeric latency 1; require a matching // @latency 1 annotation. Preserve its defined cycle behavior. Only authoritative current-top declared_latency.known=true creates a numeric annotation requirement. Preserve defined typed latency semantics, minimum transfer age, registered outputs, reset and cycle behavior; all deterministic checks remain mandatory. 

Use the frozen testbench unchanged. Pass static/interface and declared latency checks when a numeric declaration is known, xvlog compilation, xelab elaboration and xsim -runall. Unannotated numeric latency is UNKNOWN, not zero; an annotation alone is not independent behavioral proof. Tool stages require successful exit codes; synthesis also requires the SYNTH_COMPLETE marker. Simulation requires the exact standalone TEST PASSED verdict and rejects TEST FAILED, missing verdicts, tool errors and timeouts. Provided testbench coverage is not formal equivalence. Require valid retained routed reports and metric integrity; setup WNS >= 0 and hold WHS >= 0 are both mandatory for timing closure and for promotion, except timing_progress below. Missing or unknown evidence is not success.

## Objective and completion

First establish timing feasibility: the candidate must pass simulation and all verification/metric/receipt gates, with timing_met=true, WNS >= 0 and WHS >= 0. A candidate meeting those gates may replace a previous verified best whose known consistent timing evidence fails setup or hold, even when area or power increases or stays equal. Classify this as timing_recovery: a feasibility recovery, not resource or power savings. Unknown, missing or contradictory timing evidence does not establish a timing recovery. While the previous best is still timing-infeasible, a verified candidate that is also infeasible may replace it only with strictly better setup WNS and hold WHS not worse beyond a small tolerance. Classify this as timing_progress: progress toward closure, not closure; a timing-feasible candidate always outranks it, a feasible previous best is never replaced by an infeasible candidate, and a run whose best is still infeasible has not closed timing. Once both designs are timing-feasible, objective minimize_luts maps to (lut_used, ff_used) compared lexicographically: require strictly lower lut_used, or equal lut_used with strictly lower ff_used, than the previous verified best, under the same device, clock and constraints. Higher lut_used is never an objective improvement. When either design lacks a finite ff_used, only strictly lower lut_used counts. No minimum percentage gain or extra slack margin is imposed. Final evaluator ACCEPT with zero failed criteria and all deterministic promotion gates are required. DONE describes a completed experiment; best_iteration 0 retains the baseline and claims no accepted improvement. Only a promoted best_iteration > 0 establishes an accepted improvement; its recorded kind distinguishes timing recovery and timing progress from objective gain.

## Fixed measurement authority

The JSON below records source/testbench identities, actual device, clock, tool context, constraints and retained report hashes. Numeric metrics are the parsed structured evidence, with routed reports preferred. The candidate's retained synthesis script records actual permitted retiming or physical optimization settings; these never change behavioral obligations.

```json
{
  "baseline_metrics": {
    "bram_total": 50.0,
    "bram_used": 0.0,
    "dsp_total": 90,
    "dsp_used": 0,
    "dynamic_power_w": 0.017,
    "ff_pct": 0.08173076923076923,
    "ff_total": 41600,
    "ff_used": 34,
    "lut_pct": 0.07692307692307693,
    "lut_total": 20800,
    "lut_used": 16,
    "reg2reg_wns_ns": 4.907,
    "sim_error": "",
    "sim_passed": true,
    "synth_error": "",
    "timing_met": true,
    "total_power_w": 0.088,
    "whs_ns": 0.208,
    "wns_ns": 0.445
  },
  "build_spec": {
    "authority": "Complete resolved typed build contract. Defined behavior is mandatory; explicitly unspecified cases remain unspecified. Frozen implementation identities do not turn incidental values in unspecified cases into requirements.",
    "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\design_spec.json",
    "resolved_spec": {
      "connections": [],
      "external_ports": [
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "clk",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "rst",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "in_data",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 8
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "in_last",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "in_valid",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "in_ready",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "out_crc",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 16
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "out_last",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "out_valid",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "out_ready",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        }
      ],
      "modules": [
        {
          "behavior": "Streaming CRC-16/CCITT-FALSE generator over a valid/ready byte stream with a frame-end flag. Algorithm: width 16, polynomial 0x1021, initial value 0xFFFF, input and output NOT reflected, no final XOR, each byte processed most-significant bit first. One byte update of state S with byte D: S = S ^ (D << 8), then 8 times S = S[15] ? ((S << 1) ^ 0x1021) : (S << 1), masked to 16 bits. Check value: the bytes 0x31..0x39 ('123456789') sent as one frame give 0x29B1 on the last byte. The module keeps a running frame state F, equal to 0xFFFF after reset. A byte is accepted at a rising clk edge exactly when in_valid && in_ready before that edge and rst is low. For each accepted byte let C = update(F, in_data): register out_crc = C, out_last = in_last and out_valid = 1, then set F = 0xFFFF if in_last = 1 (the next accepted byte starts a new frame), else F = C. So out_crc is the CRC of every byte of the current frame up to and including this byte, and the consumer takes the frame CRC from the output whose out_last = 1. Invalid or blocked bytes never change F or the output. One output slot, capacity 1: in_ready = !out_valid || out_ready, a combinational path from out_ready; out_valid is the slot state. At an edge with out_valid && out_ready and no accepted byte, out_valid clears; at an edge that both retires and accepts, the slot is replaced and out_valid stays 1, so one byte per cycle is sustained. No bypass: a byte captured at edge k is visible after edge k and can transfer at edge k+1 at the earliest (minimum accepted-transfer age 1). While out_valid && !out_ready, out_valid, out_crc and out_last stay stable. out_crc and out_last are unspecified while out_valid = 0. Synchronous active-high rst at a rising edge clears out_valid, discards the slot, restarts the frame (F = 0xFFFF) and overrides any capture. Reset has no effect between edges (an off-edge rst pulse changes nothing), and in_ready/out_valid reflect slot state even while rst is asserted: no combinational reset gating. Producers hold in_data, in_last and in_valid while blocked. For the Python scoreboard oracle ONLY: each non-reset step is one accepted byte; keep F in state, compute C, return out_crc = C and out_last = in_last, then advance F as above. A supplied rst returns F to 0xFFFF and outputs 0; init() is the reset state. Do not model the slot, readiness or backpressure in the oracle. Each example starts from reset and after_cycles repeats the same accepted byte.",
          "clock_domains": [
            "clk"
          ],
          "compare_mode": "scoreboard",
          "examples": [
            {
              "after_cycles": 1,
              "expected": {
                "out_crc": 51074,
                "out_last": 0
              },
              "inputs": {
                "in_data": 49,
                "in_last": 0,
                "in_valid": 1,
                "out_ready": 1,
                "rst": 0
              }
            },
            {
              "after_cycles": 2,
              "expected": {
                "out_crc": 7439,
                "out_last": 0
              },
              "inputs": {
                "in_data": 0,
                "in_last": 0,
                "in_valid": 1,
                "out_ready": 1,
                "rst": 0
              }
            },
            {
              "after_cycles": 3,
              "expected": {
                "out_crc": 65280,
                "out_last": 1
              },
              "inputs": {
                "in_data": 255,
                "in_last": 1,
                "in_valid": 1,
                "out_ready": 1,
                "rst": 0
              }
            }
          ],
          "golden_model": "",
          "interface_signature": null,
          "latency": 1,
          "latency_known": true,
          "name": "crc16_stream_core",
          "parameters": {},
          "ports": [
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "clk",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "rst",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "in_data",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 8
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "in_last",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "in_valid",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "in_ready",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "out_crc",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 16
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "out_last",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "out_valid",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "out_ready",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            }
          ],
          "reset": {
            "active_high": true,
            "duration_cycles": 3,
            "kind": "sync",
            "signal": "rst"
          }
        }
      ],
      "top_name": "crc16_stream"
    },
    "sha256": "d68f5b38fd9e3c3507a687e1cbbaee37ee0dc9654bbbec8e0f696ac3a5f04720",
    "truncated": false
  },
  "clock_period_ns": 10.0,
  "declared_latency": {
    "cycles": 1,
    "known": true,
    "meaning": "A source annotation declares numeric latency only when present. This known/cycles pair is authoritative for the current top module's annotation requirement. Only known=true requires a matching numeric top annotation. Child typed-module latency does not invent a top annotation for arbitrary aggregate wrappers. When known=false, absence of a top annotation is not a failed or unverifiable criterion. Unannotated numeric latency is UNKNOWN, not zero. Preserve the source's exact observable cycles and registered behavior. Annotation presence or absence alone is not independent proof of behavioral correctness; use the fixed source contract, all defined typed latency/minimum transfer age and deterministic verification, without inventing a numeric requirement.",
    "source_path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\crc16_stream.v",
    "source_sha256": "338a8b6a14c325d702ed1f5f5bb6119c5a7365b0e5d15d6ad84751c51950682d"
  },
  "edit_scope": {
    "children": [
      "crc16_stream_core"
    ],
    "mode": "whole_design",
    "reason": "The supplied testbench instantiates the top crc16_stream and is the trusted integration authority, so every generated child module and the mechanical top form one editable unit verified through the top. Per-child generated oracles and testbenches verified the baseline children only and are not evidence for changed children.",
    "testbench_modules": [],
    "top": "crc16_stream"
  },
  "execution_context": {
    "dependencies": [],
    "implementation": "chip_top",
    "part": "xc7a35tcpg236-1",
    "period_ns": 10.0,
    "promotions": {
      "Designutils 20-1307": "ERROR",
      "Synth 8-327": "ERROR",
      "Synth 8-3352": "ERROR",
      "Synth 8-9873": "ERROR",
      "VRFC 10-3609": "ERROR"
    },
    "synthesis_template": "e007de541232c61396f4953470ee4ba65a2f8a42a642520cac4b66972b96b8b3",
    "tb": {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\inputs\\testbench_path.v",
      "sha256": "e4508d83482ccf0cc57a8263b441cb8162d1b5ab13b27e850ccff61e06e06404"
    },
    "tools": {
      "vivado_bin": {
        "path": "C:\\AMDDesignTools\\2025.2\\Vivado\\bin\\vivado.bat",
        "sha256": "4f9c05aea82a71c7086a9e5edf01ba16ea70255f69cf3420c58b805ec113e994"
      },
      "xelab_bin": {
        "path": "C:\\AMDDesignTools\\2025.2\\Vivado\\bin\\xelab.bat",
        "sha256": "512a29ace988992d7fab14ca84f20f0b4515bb69ef1d5fef0a57c5f28b72c9b1"
      },
      "xsim_bin": {
        "path": "C:\\AMDDesignTools\\2025.2\\Vivado\\bin\\xsim.bat",
        "sha256": "8819fbb54fdf9cbcaaf24c2bf72801b403d5c93e0990ba32408b56c666761d21"
      },
      "xvlog_bin": {
        "path": "C:\\AMDDesignTools\\2025.2\\Vivado\\bin\\xvlog.bat",
        "sha256": "512a29ace988992d7fab14ca84f20f0b4515bb69ef1d5fef0a57c5f28b72c9b1"
      }
    },
    "top": "crc16_stream"
  },
  "flow_and_constraints": [
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\synth.tcl",
      "sha256": "86a1273731524f2287920ddb811147ead95beeb5848e202a45503c569b949ac0",
      "text": "set_msg_config -id {VRFC 10-3609} -new_severity ERROR\r\nset_msg_config -id {Synth 8-9873} -new_severity ERROR\r\nset_msg_config -id {Designutils 20-1307} -new_severity ERROR\r\nset_msg_config -id {Synth 8-327} -new_severity ERROR\r\nset_msg_config -id {Synth 8-3352} -new_severity ERROR\r\nfile delete -force \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/no_timing_paths.txt\"\r\nset_part xc7a35tcpg236-1\r\nread_verilog \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/crc16_stream.v\"\r\nset fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/timing.xdc\" w]\r\nputs $fp {create_clock -period 10.000 -name clk [get_ports clk]}\r\nclose $fp\r\nread_xdc \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/timing.xdc\"\r\nsynth_design -top crc16_stream -flatten_hierarchy rebuilt \r\nset fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/timing_io.tcl\" w]\r\nputs $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}\r\nputs $fp {set data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]}\r\nputs $fp {if {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}}\r\nputs $fp {if {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}}\r\nclose $fp\r\nsource \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/timing_io.tcl\"\r\nreport_utilization -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/utilization.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/timing.rpt\"\r\nopt_design\r\nplace_design\r\n\r\nroute_design\r\nreport_utilization -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/utilization_routed.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/timing_routed.rpt\"\r\ncatch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/timing_reg2reg.rpt\" } }\r\nreport_design_analysis -logic_level_distribution -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/design_analysis.rpt\"\r\nreport_power -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/power.rpt\"\r\ncatch { report_methodology -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/methodology.rpt\" }\r\ncatch { report_qor_suggestions -file \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/qor_suggestions.rpt\" }\r\nif {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t4-01/tier4_i3wfbtoa/crc16_stream_build/iter_000/no_timing_paths.txt\" w]; puts $fp \"no_paths period_ns 10.000\"; close $fp }\r\nputs \"SYNTH_COMPLETE\"\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\timing.xdc",
      "sha256": "fa142c09f0fadb5e303ca9fea08c02bc353451533e44aeee9cd9a0231cc8bede",
      "text": "create_clock -period 10.000 -name clk [get_ports clk]\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\timing_io.tcl",
      "sha256": "21944c8a03b5932dc6d657933f15366f39ff79742a789d7a691793f9473a71d3",
      "text": "if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}\r\nset data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]\r\nif {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}\r\nif {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}\r\n",
      "truncated": false
    }
  ],
  "implementation": {
    "meaning": "Chip-top implementation: the top is the whole FPGA design. Every port bit gets an I/O buffer on a package pin, and data ports have zero input and output delay to clk, so the routed WNS and WHS include pad delay. Utilization includes the I/O buffers.",
    "mode": "chip_top"
  },
  "part": "xc7a35tcpg236-1",
  "report_manifest": [
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\power.rpt",
      "sha256": "00d5358dfcf27e91e283add9044bdfa6e852f6bfc1f033b624130205d29ff46a"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\timing.rpt",
      "sha256": "287d0f97f30bdc5a2bb2d7fd8fcc6366f966a0e4cbcff9611b778a6408ac51be"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\timing_reg2reg.rpt",
      "sha256": "100375f69b3c2df18f92b0949b20bec4881864dc16cde5cb1b10cb1ad9808d05"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\timing_routed.rpt",
      "sha256": "a066440b9945133010f543ad8f4a9b37a1aed31850ce711a222183db9fe5c36e"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\utilization.rpt",
      "sha256": "008b9333808f6f1c1c335329d928a645ac4be38bfd5a11649f19529e6e60dbd0"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\utilization_routed.rpt",
      "sha256": "e71d719c7cf4ceda05180b9850845245f50fe826278f233683d87e030954cfbf"
    }
  ],
  "sources": [
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\iter_000\\crc16_stream.v",
      "sha256": "338a8b6a14c325d702ed1f5f5bb6119c5a7365b0e5d15d6ad84751c51950682d"
    }
  ],
  "testbench": {
    "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t4-01\\tier4_i3wfbtoa\\crc16_stream_build\\inputs\\testbench_path.v",
    "sha256": "e4508d83482ccf0cc57a8263b441cb8162d1b5ab13b27e850ccff61e06e06404"
  },
  "testbench_top": "crc16_stream_tb",
  "top_module": "crc16_stream"
}
```
