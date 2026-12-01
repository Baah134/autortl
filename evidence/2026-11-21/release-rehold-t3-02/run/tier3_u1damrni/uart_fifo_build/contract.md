# Fixed optimization contract

This contract is rendered by the harness from immutable run evidence. Planner, generator and evaluator cannot amend its requirements.

## Behavioral obligations

The complete resolved typed build specification below is the behavioral authority. Preserve all defined behavior, supported parameter semantics, reset priority, observable cycles, latency, throughput, flags and handshakes. Preserve top ports and parameter defaults. Explicitly unspecified cases remain unspecified: do not impose blanket equality to incidental frozen implementation values in those cases, including invalid output payload when the spec leaves it unspecified. This does not relax specified valid payloads, transfers or cycle behavior. Source hashes identify the measured implementation, not additional semantic obligations. No new pipeline stages, extra cycles, interfaces or invented thresholds.

## Edit boundary

The editable source is one unit holding every generated child module (byte_fifo, uart_tx) and the top uart_fifo, children first and top last; no frozen companion is compiled beside it. Only the top uart_fifo carries the interface contract: its name, ports, parameters and defaults, reset, clocking, latency annotation rule and every observable cycle at its ports are fixed. Child module names, ports and boundaries are internal and may change while the top's contract holds. Every candidate must define uart_fifo; modules the trusted testbench instantiates directly (uart_tx) must stay defined and be live-reached from uart_fifo. Every candidate is verified by the trusted integration testbench below and every other gate. The per-child generated oracles and testbenches verified the baseline children only; they are not evidence for changed children and must not be cited as such. Typed child contracts in the build spec describe the baseline decomposition; their composed behavior at the top's ports remains mandatory. Their latency fields and annotations bind nothing on their own: a child module needs no // @latency annotation, and a missing or changed child annotation is never a failed criterion (evaluator_requires_child_latency_annotation).

## Implementation flow

Mode chip_top, fixed by the harness. Chip-top implementation: the top is the whole FPGA design. Every port bit gets an I/O buffer on a package pin, and data ports have zero input and output delay to clk, so the routed WNS and WHS include pad delay. Utilization includes the I/O buffers.

## Verification gates

The current top's numeric latency is UNKNOWN, not zero. Its missing @latency annotation is neither FAIL nor INVESTIGATE and must not block ACCEPT. Do not invent a numeric top annotation from child typed-module metadata or an arbitrary aggregate wrapper. Only authoritative current-top declared_latency.known=true creates a numeric annotation requirement. Preserve defined typed latency semantics, minimum transfer age, registered outputs, reset and cycle behavior; all deterministic checks remain mandatory. 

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
    "dynamic_power_w": 0.011,
    "ff_pct": 0.0673076923076923,
    "ff_total": 41600,
    "ff_used": 28,
    "lut_pct": 0.18269230769230768,
    "lut_total": 20800,
    "lut_used": 38,
    "reg2reg_wns_ns": 4.51,
    "sim_error": "",
    "sim_passed": true,
    "synth_error": "",
    "timing_met": true,
    "total_power_w": 0.082,
    "whs_ns": 0.147,
    "wns_ns": 0.109
  },
  "build_spec": {
    "authority": "Complete resolved typed build contract. Defined behavior is mandatory; explicitly unspecified cases remain unspecified. Frozen implementation identities do not turn incidental values in unspecified cases into requirements.",
    "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\design_spec.json",
    "resolved_spec": {
      "connections": [
        {
          "dst_module": "uart_tx",
          "dst_port": "tx_data",
          "src_module": "byte_fifo",
          "src_port": "out_data"
        },
        {
          "dst_module": "uart_tx",
          "dst_port": "tx_valid",
          "src_module": "byte_fifo",
          "src_port": "out_valid"
        },
        {
          "dst_module": "byte_fifo",
          "dst_port": "out_ready",
          "src_module": "uart_tx",
          "src_port": "tx_ready"
        }
      ],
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
          "name": "in_valid",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "in_ready",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "tx",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        }
      ],
      "modules": [
        {
          "behavior": "Implement a synchronous first-word-fall-through byte FIFO with DEPTH waiting entries. For the default DEPTH of 8, use eight 7-series LUTRAM bit slices with synchronous writes and asynchronous head reads, wrap 3-bit read and write pointers naturally, and use a 4-bit occupancy count. For other positive DEPTH values, size the pointers and count from DEPTH and wrap pointers at DEPTH minus one. Drive in_ready high exactly when the registered count is less than DEPTH and out_valid high exactly when it is nonzero. Drive out_data from the oldest waiting byte when out_valid is high and to zero when it is low. At the next rising edge with rst low, enqueue in_data if in_valid and in_ready are high and dequeue the pre-edge head if out_valid and out_ready are high. Advance each pointer only for its respective operation. Increment occupancy for enqueue alone, decrement it for dequeue alone, and hold it otherwise. An enqueue into an empty FIFO first makes the byte available just after that edge, so its earliest dequeue is the following rising edge. A full FIFO rejects an input even if a dequeue occurs on the same edge, and in_ready goes high just after that dequeue. A stalled valid head remains stable. Synchronous active-high reset takes priority over both operations and clears occupancy and pointers. The empty output decode hides the storage contents, so the LUTRAM cells need no reset. Latency 1 selects the observation just after the rising edge.",
          "clock_domains": [
            "clk"
          ],
          "compare_mode": "fixed_latency",
          "examples": [
            {
              "after_cycles": 1,
              "expected": {
                "in_ready": 1,
                "out_data": 0,
                "out_valid": 0
              },
              "inputs": {
                "in_data": 165,
                "in_valid": 1,
                "out_ready": 1,
                "rst": 1
              }
            },
            {
              "after_cycles": 1,
              "expected": {
                "in_ready": 1,
                "out_data": 165,
                "out_valid": 1
              },
              "inputs": {
                "in_data": 165,
                "in_valid": 1,
                "out_ready": 1,
                "rst": 0
              }
            },
            {
              "after_cycles": 8,
              "expected": {
                "in_ready": 0,
                "out_data": 60,
                "out_valid": 1
              },
              "inputs": {
                "in_data": 60,
                "in_valid": 1,
                "out_ready": 0,
                "rst": 0
              }
            }
          ],
          "golden_model": "",
          "interface_signature": null,
          "latency": 1,
          "latency_known": true,
          "name": "byte_fifo",
          "parameters": {
            "DEPTH": 8
          },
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
              "name": "in_valid",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "in_ready",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "out_data",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 8
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "out_valid",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "out_ready",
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
        },
        {
          "behavior": "Accept tx_data at rising edge s when rst is low and tx_valid and tx_ready are high, and drive the registered tx low just after that edge to start the frame. For P equal to CLKS_PER_BIT, use a phase counter of ceil(log2(P)) bits running from 0 through P minus 1 and a 4-bit frame-bit index running from 0 through 9. This supports every P from 2 through 255. After edge s+j for 0 through 10*P minus 1, tx is frame bit floor(j/P). Emit start bit zero, the eight sampled data bits least significant bit first, then stop bit one. Load the accepted payload into an 8-bit shift register at frame start, feed its low bit to the tx register at data-bit boundaries, and shift on those boundaries. Hold tx between bit boundaries. Decode tx_ready from registered state so it is high while idle and during the final stop-bit cycle, after s+10*P-1 and before s+10*P. At edge s+10*P, start the next frame immediately if a byte is offered, or enter idle with tx high. Idle tx stays high. Synchronous active-high reset takes priority over acceptance and progression, abandons the frame, and leaves tx and tx_ready high after the reset edge. A reset pulse spanning no rising edge has no effect. Latency 1 selects the observation just after the rising edge, so the accepting edge itself produces the start bit.",
          "clock_domains": [
            "clk"
          ],
          "compare_mode": "fixed_latency",
          "examples": [
            {
              "after_cycles": 1,
              "expected": {
                "tx": 1,
                "tx_ready": 1
              },
              "inputs": {
                "rst": 1,
                "tx_data": 1,
                "tx_valid": 1
              }
            },
            {
              "after_cycles": 1,
              "expected": {
                "tx": 0,
                "tx_ready": 0
              },
              "inputs": {
                "rst": 0,
                "tx_data": 1,
                "tx_valid": 1
              }
            },
            {
              "after_cycles": 17,
              "expected": {
                "tx": 1,
                "tx_ready": 0
              },
              "inputs": {
                "rst": 0,
                "tx_data": 1,
                "tx_valid": 1
              }
            }
          ],
          "golden_model": "",
          "interface_signature": null,
          "latency": 1,
          "latency_known": true,
          "name": "uart_tx",
          "parameters": {
            "CLKS_PER_BIT": 16
          },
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
              "name": "tx_data",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 8
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "tx_valid",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "tx_ready",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "tx",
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
      "top_name": "uart_fifo"
    },
    "sha256": "989166cabb32f0ba548d8a232f18a8846f8c245f7ee83ef31d51145f6e1d0b9b",
    "truncated": false
  },
  "clock_period_ns": 10.0,
  "declared_latency": {
    "cycles": null,
    "known": false,
    "meaning": "A source annotation declares numeric latency only when present. This known/cycles pair is authoritative for the current top module's annotation requirement. Only known=true requires a matching numeric top annotation. Child typed-module latency does not invent a top annotation for arbitrary aggregate wrappers. When known=false, absence of a top annotation is not a failed or unverifiable criterion. Unannotated numeric latency is UNKNOWN, not zero. Preserve the source's exact observable cycles and registered behavior. Annotation presence or absence alone is not independent proof of behavioral correctness; use the fixed source contract, all defined typed latency/minimum transfer age and deterministic verification, without inventing a numeric requirement.",
    "source_path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\uart_fifo.v",
    "source_sha256": "e26d32359770badefde0ac8197f9a16a3ffbd5e69b0a80b92a6be1fd9c7f71cf"
  },
  "edit_scope": {
    "children": [
      "byte_fifo",
      "uart_tx"
    ],
    "mode": "whole_design",
    "reason": "The supplied testbench instantiates the top uart_fifo and is the trusted integration authority, so every generated child module and the mechanical top form one editable unit verified through the top. Per-child generated oracles and testbenches verified the baseline children only and are not evidence for changed children.",
    "testbench_modules": [
      "uart_tx"
    ],
    "top": "uart_fifo"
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
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\inputs\\testbench_path.v",
      "sha256": "c77a10ce7eb5a023aed43e8142817c7bbe16465ec6f6f81bcb8f8b302c1dd8db"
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
    "top": "uart_fifo"
  },
  "flow_and_constraints": [
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\synth.tcl",
      "sha256": "ee1ba04750def8ead55380183a3b9433ba6892c37cc017f137ce0e020dd62780",
      "text": "set_msg_config -id {VRFC 10-3609} -new_severity ERROR\r\nset_msg_config -id {Synth 8-9873} -new_severity ERROR\r\nset_msg_config -id {Designutils 20-1307} -new_severity ERROR\r\nset_msg_config -id {Synth 8-327} -new_severity ERROR\r\nset_msg_config -id {Synth 8-3352} -new_severity ERROR\r\nfile delete -force \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/no_timing_paths.txt\"\r\nset_part xc7a35tcpg236-1\r\nread_verilog \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/uart_fifo.v\"\r\nset fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/timing.xdc\" w]\r\nputs $fp {create_clock -period 10.000 -name clk [get_ports clk]}\r\nclose $fp\r\nread_xdc \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/timing.xdc\"\r\nsynth_design -top uart_fifo -flatten_hierarchy rebuilt \r\nset fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/timing_io.tcl\" w]\r\nputs $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}\r\nputs $fp {set data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]}\r\nputs $fp {if {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}}\r\nputs $fp {if {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}}\r\nclose $fp\r\nsource \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/timing_io.tcl\"\r\nreport_utilization -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/utilization.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/timing.rpt\"\r\nopt_design\r\nplace_design\r\n\r\nroute_design\r\nreport_utilization -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/utilization_routed.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/timing_routed.rpt\"\r\ncatch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/timing_reg2reg.rpt\" } }\r\nreport_design_analysis -logic_level_distribution -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/design_analysis.rpt\"\r\nreport_power -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/power.rpt\"\r\ncatch { report_methodology -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/methodology.rpt\" }\r\ncatch { report_qor_suggestions -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/qor_suggestions.rpt\" }\r\nif {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-02/tier3_u1damrni/uart_fifo_build/iter_000/no_timing_paths.txt\" w]; puts $fp \"no_paths period_ns 10.000\"; close $fp }\r\nputs \"SYNTH_COMPLETE\"\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\timing.xdc",
      "sha256": "fa142c09f0fadb5e303ca9fea08c02bc353451533e44aeee9cd9a0231cc8bede",
      "text": "create_clock -period 10.000 -name clk [get_ports clk]\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\timing_io.tcl",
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
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\power.rpt",
      "sha256": "dc72fda4bb922f7ab3c7629cedfda5f2bec5e984ca40733e169d5ca1d6e46039"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\timing.rpt",
      "sha256": "f54799b7d7b55f0b3abe50b434415bb25fd701cc3e904601c3a8500b58c0a371"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\timing_reg2reg.rpt",
      "sha256": "96d7da6bca4559f64ee1a1a101de6baf0259e422c46d2b407c360528dee99038"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\timing_routed.rpt",
      "sha256": "c1de74e86cc8912ded257a5be434a509aa64f95a46e2d419ec9645ff9aef3eeb"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\utilization.rpt",
      "sha256": "55e72cf7b7b1d763815c5c18961a634b7222b43aec43a3c1c4edd205b7cf12f5"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\utilization_routed.rpt",
      "sha256": "4439d1c7ba1dbc1405049ccd77484515fd9e3fd09a9904a724c974da5a95656a"
    }
  ],
  "sources": [
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\iter_000\\uart_fifo.v",
      "sha256": "e26d32359770badefde0ac8197f9a16a3ffbd5e69b0a80b92a6be1fd9c7f71cf"
    }
  ],
  "testbench": {
    "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-02\\tier3_u1damrni\\uart_fifo_build\\inputs\\testbench_path.v",
    "sha256": "c77a10ce7eb5a023aed43e8142817c7bbe16465ec6f6f81bcb8f8b302c1dd8db"
  },
  "testbench_top": "uart_fifo_tb",
  "top_module": "uart_fifo"
}
```
