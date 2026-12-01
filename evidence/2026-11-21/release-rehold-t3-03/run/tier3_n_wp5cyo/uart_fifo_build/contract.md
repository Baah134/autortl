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
    "dynamic_power_w": 0.012,
    "ff_pct": 0.0673076923076923,
    "ff_total": 41600,
    "ff_used": 28,
    "lut_pct": 0.18269230769230768,
    "lut_total": 20800,
    "lut_used": 38,
    "reg2reg_wns_ns": 5.521,
    "sim_error": "",
    "sim_passed": true,
    "synth_error": "",
    "timing_met": false,
    "total_power_w": 0.082,
    "whs_ns": 0.083,
    "wns_ns": -0.364
  },
  "build_spec": {
    "authority": "Complete resolved typed build contract. Defined behavior is mandatory; explicitly unspecified cases remain unspecified. Frozen implementation identities do not turn incidental values in unspecified cases into requirements.",
    "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\design_spec.json",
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
          "behavior": "Implement a synchronous first-word-fall-through FIFO with DEPTH waiting-byte slots and no input-to-output bypass. Before each rising edge, in_ready is high exactly when the registered occupancy is less than DEPTH, out_valid is high exactly when occupancy is nonzero, and out_data is the oldest waiting byte or 0 when empty. At the next rising edge with rst low, append in_data only if in_valid and in_ready were high, and remove the oldest byte only if out_valid and out_ready were high. Simultaneous removal and append preserve occupancy and order. An empty FIFO cannot remove a byte at the edge that first accepts it. A full FIFO cannot append at an edge that removes a byte, and in_ready rises just after that edge. At a rising edge with rst high, clear occupancy and reset both pointers with priority over both transfers, so in_ready is 1, out_valid is 0 and out_data is 0 just after the edge. A reset pulse spanning no rising edge has no effect. Use a circular buffer with synchronous writes and asynchronous head reads to favor distributed RAM on 7-series devices. At DEPTH = 8, use two 3-bit pointers and a 4-bit occupancy count. The reset need only invalidate stored bytes, since the empty output is explicitly zero. Latency 1 observes the outputs just after the rising edge that applies the inputs.",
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
                "in_valid": 0,
                "out_ready": 1,
                "rst": 0
              }
            },
            {
              "after_cycles": 2,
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
                "out_data": 90,
                "out_valid": 1
              },
              "inputs": {
                "in_data": 90,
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
          "behavior": "Let P equal CLKS_PER_BIT and F equal 10 times P. Accept and sample tx_data at a rising edge s when rst is low and tx_valid and tx_ready were high. The start bit begins just after edge s. After edge s+j for 0 <= j < F, the registered tx output is frame bit floor(j/P), with bit 0 low, bits 1 through 8 carrying the sampled data least significant bit first, and bit 9 high. Derive tx_ready only from registered state. It is high when idle and during the last clk cycle of the stop bit, from just after s+F-1 until s+F. At the next rising edge s+F, an accepted byte begins its start bit immediately. Otherwise the line idles high. A rising edge with rst high overrides acceptance and frame progress, abandons the frame, sets tx high and puts the transmitter in the ready idle state. A reset pulse spanning no rising edge has no effect. Use a byte shift register and a 4-bit frame position to select start, data and stop, with a bit timer sized to ceil(log2(P)) that counts elapsed cycles from 0 through P-1. At acceptance the elapsed count and frame position are both zero. At the next rising edge after a nonfinal bit reaches P-1, advance the frame position and reset the elapsed count. This supports every P from 2 through 255 without an indexed byte multiplexer or an extra stage on tx. Latency 1 observes tx and tx_ready just after the rising edge that applies the inputs.",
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
                "tx_data": 165,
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
                "tx_data": 165,
                "tx_valid": 1
              }
            },
            {
              "after_cycles": 160,
              "expected": {
                "tx": 1,
                "tx_ready": 1
              },
              "inputs": {
                "rst": 0,
                "tx_data": 0,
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
    "sha256": "d0df7443006f90a5ac64ebbd61ccca663e63bc33e564857b3a87f3d400b2cda2",
    "truncated": false
  },
  "clock_period_ns": 10.0,
  "declared_latency": {
    "cycles": null,
    "known": false,
    "meaning": "A source annotation declares numeric latency only when present. This known/cycles pair is authoritative for the current top module's annotation requirement. Only known=true requires a matching numeric top annotation. Child typed-module latency does not invent a top annotation for arbitrary aggregate wrappers. When known=false, absence of a top annotation is not a failed or unverifiable criterion. Unannotated numeric latency is UNKNOWN, not zero. Preserve the source's exact observable cycles and registered behavior. Annotation presence or absence alone is not independent proof of behavioral correctness; use the fixed source contract, all defined typed latency/minimum transfer age and deterministic verification, without inventing a numeric requirement.",
    "source_path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\uart_fifo.v",
    "source_sha256": "edf4e2ba8ae2e5b1c892d3dc6a1363414d89fb3002d8029e4e2fa9460322e380"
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
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\inputs\\testbench_path.v",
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
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\synth.tcl",
      "sha256": "66a95896e38cb0fcb65fc82e8b5bb7c6b13c725ad6a9adc43b4b85962067e898",
      "text": "set_msg_config -id {VRFC 10-3609} -new_severity ERROR\r\nset_msg_config -id {Synth 8-9873} -new_severity ERROR\r\nset_msg_config -id {Designutils 20-1307} -new_severity ERROR\r\nset_msg_config -id {Synth 8-327} -new_severity ERROR\r\nset_msg_config -id {Synth 8-3352} -new_severity ERROR\r\nfile delete -force \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/no_timing_paths.txt\"\r\nset_part xc7a35tcpg236-1\r\nread_verilog \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/uart_fifo.v\"\r\nset fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/timing.xdc\" w]\r\nputs $fp {create_clock -period 10.000 -name clk [get_ports clk]}\r\nclose $fp\r\nread_xdc \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/timing.xdc\"\r\nsynth_design -top uart_fifo -flatten_hierarchy rebuilt \r\nset fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/timing_io.tcl\" w]\r\nputs $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}\r\nputs $fp {set data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]}\r\nputs $fp {if {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}}\r\nputs $fp {if {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}}\r\nclose $fp\r\nsource \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/timing_io.tcl\"\r\nreport_utilization -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/utilization.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/timing.rpt\"\r\nopt_design\r\nplace_design\r\n\r\nroute_design\r\nreport_utilization -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/utilization_routed.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/timing_routed.rpt\"\r\ncatch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/timing_reg2reg.rpt\" } }\r\nreport_design_analysis -logic_level_distribution -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/design_analysis.rpt\"\r\nreport_power -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/power.rpt\"\r\ncatch { report_methodology -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/methodology.rpt\" }\r\ncatch { report_qor_suggestions -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/qor_suggestions.rpt\" }\r\nif {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-03/tier3_n_wp5cyo/uart_fifo_build/iter_000/no_timing_paths.txt\" w]; puts $fp \"no_paths period_ns 10.000\"; close $fp }\r\nputs \"SYNTH_COMPLETE\"\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\timing.xdc",
      "sha256": "fa142c09f0fadb5e303ca9fea08c02bc353451533e44aeee9cd9a0231cc8bede",
      "text": "create_clock -period 10.000 -name clk [get_ports clk]\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\timing_io.tcl",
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
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\power.rpt",
      "sha256": "1302f36f22ca5e368131cb9877caaa1acb8876606fd10fa1732949d25ec39bc6"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\timing.rpt",
      "sha256": "c022233be767ffde7a3da7f998320fc87651a933f5856736fa4bf211efd2c7c6"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\timing_reg2reg.rpt",
      "sha256": "2cf698c6a195af3184e0f97757c64ec911dff02317d09d840eadfc956271f4bb"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\timing_routed.rpt",
      "sha256": "e1a9d4754bc2215cd61e792bd26137050c0dfd23b2a9f14397fe80839543bf09"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\utilization.rpt",
      "sha256": "af699c8c6326ac0bcf3bc017bca2e384c8c3d2a5b0fa8cca3413516c65065b1c"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\utilization_routed.rpt",
      "sha256": "7dfc7f1a49aa131e7232e83cf9fc9c460fd77cf125224373d2574142d95f6032"
    }
  ],
  "sources": [
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\iter_000\\uart_fifo.v",
      "sha256": "edf4e2ba8ae2e5b1c892d3dc6a1363414d89fb3002d8029e4e2fa9460322e380"
    }
  ],
  "testbench": {
    "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-03\\tier3_n_wp5cyo\\uart_fifo_build\\inputs\\testbench_path.v",
    "sha256": "c77a10ce7eb5a023aed43e8142817c7bbe16465ec6f6f81bcb8f8b302c1dd8db"
  },
  "testbench_top": "uart_fifo_tb",
  "top_module": "uart_fifo"
}
```
