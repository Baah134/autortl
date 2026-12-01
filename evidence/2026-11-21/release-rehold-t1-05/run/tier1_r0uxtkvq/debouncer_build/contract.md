# Fixed optimization contract

This contract is rendered by the harness from immutable run evidence. Planner, generator and evaluator cannot amend its requirements.

## Behavioral obligations

The complete resolved typed build specification below is the behavioral authority. Preserve all defined behavior, supported parameter semantics, reset priority, observable cycles, latency, throughput, flags and handshakes. Preserve top ports and parameter defaults. Explicitly unspecified cases remain unspecified: do not impose blanket equality to incidental frozen implementation values in those cases, including invalid output payload when the spec leaves it unspecified. This does not relax specified valid payloads, transfers or cycle behavior. Source hashes identify the measured implementation, not additional semantic obligations. No new pipeline stages, extra cycles, interfaces or invented thresholds.

## Edit boundary

Only the top debouncer_top is editable; generated children are frozen companions. Reason: No trusted independent integration testbench was supplied. The integration testbench was adapted from the generated child testbench, so it cannot independently verify changed children; generated children stay frozen companions verified by their own generated checks, and only the top wrapper is editable.

## Implementation flow

Mode chip_top, fixed by the harness. Chip-top implementation: the top is the whole FPGA design. Every port bit gets an I/O buffer on a package pin, and data ports have zero input and output delay to clk, so the routed WNS and WHS include pad delay. Utilization includes the I/O buffers.

## Verification gates

The current top has known numeric latency 0; require a matching // @latency 0 annotation. Preserve its defined cycle behavior. Only authoritative current-top declared_latency.known=true creates a numeric annotation requirement. Preserve defined typed latency semantics, minimum transfer age, registered outputs, reset and cycle behavior; all deterministic checks remain mandatory. 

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
    "dynamic_power_w": 0.003,
    "ff_pct": 0.009615384615384616,
    "ff_total": 41600,
    "ff_used": 4,
    "lut_pct": 0.014423076923076924,
    "lut_total": 20800,
    "lut_used": 3,
    "reg2reg_wns_ns": 6.709,
    "sim_error": "",
    "sim_passed": true,
    "synth_error": "",
    "timing_met": true,
    "total_power_w": 0.073,
    "whs_ns": 0.057,
    "wns_ns": 0.57
  },
  "build_spec": {
    "authority": "Complete resolved typed build contract. Defined behavior is mandatory; explicitly unspecified cases remain unspecified. Frozen implementation identities do not turn incidental values in unspecified cases into requirements.",
    "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\design_spec.json",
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
          "name": "noisy",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "clean",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        }
      ],
      "modules": [
        {
          "behavior": "On each rising edge of clk, active-high rst takes priority, sets the registered output clean to 0, and clears the consecutive count. With rst low, clean takes the value of noisy on the eighth consecutive rising edge at which noisy differs from clean. Until that edge, clean holds its previous value. Any sample equal to clean clears the count. Use clean as the comparison value and a 3-bit counter for the preceding zero through seven mismatching samples, clearing the counter on the same edge that updates clean. This uses four state flip-flops and requires no separate candidate register, DSP48, or BRAM. Fixed latency 0 observes the registered value before the rising edge of the sampled step. Starting from reset with rst low and noisy held high, the eighth step observes clean = 0 before its rising edge, that edge updates clean to 1, and the ninth step observes clean = 1.",
          "clock_domains": [
            "clk"
          ],
          "compare_mode": "fixed_latency",
          "examples": [
            {
              "after_cycles": 7,
              "expected": {
                "clean": 0
              },
              "inputs": {
                "noisy": 1,
                "rst": 0
              }
            },
            {
              "after_cycles": 9,
              "expected": {
                "clean": 1
              },
              "inputs": {
                "noisy": 1,
                "rst": 0
              }
            },
            {
              "after_cycles": 9,
              "expected": {
                "clean": 0
              },
              "inputs": {
                "noisy": 1,
                "rst": 1
              }
            }
          ],
          "golden_model": "",
          "interface_signature": null,
          "latency": 0,
          "latency_known": true,
          "name": "debouncer",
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
              "name": "noisy",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "clean",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            }
          ],
          "reset": {
            "active_high": true,
            "duration_cycles": 5,
            "kind": "sync",
            "signal": "rst"
          }
        }
      ],
      "top_name": "debouncer_top"
    },
    "sha256": "abeb0f5d15ba08f736fc04f140cb8cbe69d1572ab94e8065804f667fb8840593",
    "truncated": false
  },
  "clock_period_ns": 10.0,
  "declared_latency": {
    "cycles": 0,
    "known": true,
    "meaning": "A source annotation declares numeric latency only when present. This known/cycles pair is authoritative for the current top module's annotation requirement. Only known=true requires a matching numeric top annotation. Child typed-module latency does not invent a top annotation for arbitrary aggregate wrappers. When known=false, absence of a top annotation is not a failed or unverifiable criterion. Unannotated numeric latency is UNKNOWN, not zero. Preserve the source's exact observable cycles and registered behavior. Annotation presence or absence alone is not independent proof of behavioral correctness; use the fixed source contract, all defined typed latency/minimum transfer age and deterministic verification, without inventing a numeric requirement.",
    "source_path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\debouncer_top.v",
    "source_sha256": "fcd15057f7008543f609741c041dfff2011b88d4bda20a1fe70669b19c2ef1f0"
  },
  "edit_scope": {
    "children": [
      "debouncer"
    ],
    "mode": "frozen_children",
    "reason": "No trusted independent integration testbench was supplied. The integration testbench was adapted from the generated child testbench, so it cannot independently verify changed children; generated children stay frozen companions verified by their own generated checks, and only the top wrapper is editable.",
    "testbench_modules": [],
    "top": "debouncer_top"
  },
  "execution_context": {
    "dependencies": [
      {
        "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\modules_rev1\\debouncer\\debouncer.v",
        "sha256": "d7bbef29fe1fac09395692767b0c88379797b42e50d2cb2deef3c27f5f0d915a"
      }
    ],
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
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\debouncer_top_tb.v",
      "sha256": "d6d0e66aca34223c359aeb8a5a3c82afe8e30e6d238d82a7faa285a99c634ac0"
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
    "top": "debouncer_top"
  },
  "flow_and_constraints": [
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\synth.tcl",
      "sha256": "ece4dce10094281f46fc179d22e5ebd178a1df81d75520a7e9e5604f4e939f89",
      "text": "set_msg_config -id {VRFC 10-3609} -new_severity ERROR\r\nset_msg_config -id {Synth 8-9873} -new_severity ERROR\r\nset_msg_config -id {Designutils 20-1307} -new_severity ERROR\r\nset_msg_config -id {Synth 8-327} -new_severity ERROR\r\nset_msg_config -id {Synth 8-3352} -new_severity ERROR\r\nfile delete -force \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/no_timing_paths.txt\"\r\nset_part xc7a35tcpg236-1\r\nread_verilog \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/debouncer_top.v\" \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/modules_rev1/debouncer/debouncer.v\"\r\nset fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/timing.xdc\" w]\r\nputs $fp {create_clock -period 10.000 -name clk [get_ports clk]}\r\nclose $fp\r\nread_xdc \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/timing.xdc\"\r\nsynth_design -top debouncer_top -flatten_hierarchy rebuilt \r\nset fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/timing_io.tcl\" w]\r\nputs $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}\r\nputs $fp {set data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]}\r\nputs $fp {if {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}}\r\nputs $fp {if {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}}\r\nclose $fp\r\nsource \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/timing_io.tcl\"\r\nreport_utilization -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/utilization.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/timing.rpt\"\r\nopt_design\r\nplace_design\r\n\r\nroute_design\r\nreport_utilization -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/utilization_routed.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/timing_routed.rpt\"\r\ncatch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/timing_reg2reg.rpt\" } }\r\nreport_design_analysis -logic_level_distribution -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/design_analysis.rpt\"\r\nreport_power -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/power.rpt\"\r\ncatch { report_methodology -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/methodology.rpt\" }\r\ncatch { report_qor_suggestions -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/qor_suggestions.rpt\" }\r\nif {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/debouncer_build/iter_000/no_timing_paths.txt\" w]; puts $fp \"no_paths period_ns 10.000\"; close $fp }\r\nputs \"SYNTH_COMPLETE\"\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\timing.xdc",
      "sha256": "fa142c09f0fadb5e303ca9fea08c02bc353451533e44aeee9cd9a0231cc8bede",
      "text": "create_clock -period 10.000 -name clk [get_ports clk]\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\timing_io.tcl",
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
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\power.rpt",
      "sha256": "68bea752cd564babb5395a86d677a131ca7ee874ad3bef232c4cd628e1838254"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\timing.rpt",
      "sha256": "1b4a0d9850c5ec0afd68cde5acfc476a3f436d77a8f74af9ef741c5f277e3b03"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\timing_reg2reg.rpt",
      "sha256": "eea5c5cbd6510d3ac693d081aabb7ad5764466e63ab75e9d167faedf7a985f0a"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\timing_routed.rpt",
      "sha256": "f934654e6f19b4ebf07eef2c73a9c40040b776157fc543e0f85e08098165272e"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\utilization.rpt",
      "sha256": "90737e171aacf912351f1cde9e1d283dc35e94e5b0c593e14598f9ee01f3e342"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\utilization_routed.rpt",
      "sha256": "2c186e3a113e89244ba498e53eb2f909f497c0e1f08b932b3c6c3dc6beb283a4"
    }
  ],
  "sources": [
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\iter_000\\debouncer_top.v",
      "sha256": "fcd15057f7008543f609741c041dfff2011b88d4bda20a1fe70669b19c2ef1f0"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\modules_rev1\\debouncer\\debouncer.v",
      "sha256": "d7bbef29fe1fac09395692767b0c88379797b42e50d2cb2deef3c27f5f0d915a"
    }
  ],
  "testbench": {
    "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\debouncer_build\\debouncer_top_tb.v",
    "sha256": "d6d0e66aca34223c359aeb8a5a3c82afe8e30e6d238d82a7faa285a99c634ac0"
  },
  "testbench_top": "debouncer_top_tb",
  "top_module": "debouncer_top"
}
```
