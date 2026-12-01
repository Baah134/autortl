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
    "ff_pct": 0.0625,
    "ff_total": 41600,
    "ff_used": 26,
    "lut_pct": 0.1875,
    "lut_total": 20800,
    "lut_used": 39,
    "reg2reg_wns_ns": 5.438,
    "sim_error": "",
    "sim_passed": true,
    "synth_error": "",
    "timing_met": false,
    "total_power_w": 0.082,
    "whs_ns": 0.154,
    "wns_ns": -0.982
  },
  "build_spec": {
    "authority": "Complete resolved typed build contract. Defined behavior is mandatory; explicitly unspecified cases remain unspecified. Frozen implementation identities do not turn incidental values in unspecified cases into requirements.",
    "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\design_spec.json",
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
          "behavior": "Implement a synchronous first-word-fall-through byte FIFO with capacity DEPTH and instantiate it at DEPTH = 8. Derive in_ready from registered occupancy being below DEPTH and out_valid from registered occupancy being nonzero. Expose the oldest waiting byte on out_data whenever out_valid is high and drive out_data to zero when empty. At the next rising edge with rst low, enqueue in_data when in_valid and in_ready are high and dequeue the pre-edge head when out_valid and out_ready are high. When both transfers occur, advance both pointers and preserve occupancy. An enqueue into an empty FIFO makes the byte visible just after that edge, so the UART can start its frame at the following rising edge. When full, a dequeue reopens input readiness just after its edge. Reset has priority at the rising edge and discards all queued bytes, leaving in_ready high, out_valid low and out_data zero. A reset pulse spanning no rising edge has no effect. For xc7a35tcpg236-1 at 100.0 MHz, use a circular byte store with synchronous writes and an asynchronous head read suitable for distributed RAM. Use wrapping read and write pointers with wrap bits to distinguish full from empty from registered state. Reset the pointers and mask the empty read to zero so the byte store needs no reset.",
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
                "in_data": 173,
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
          "behavior": "Accept and sample tx_data at rising edge s when rst is low and pre-edge tx_valid and tx_ready are high. Drive registered tx low just after edge s. With P = CLKS_PER_BIT, after edge s+j for j from 0 through 10P-1, drive frame bit floor(j/P), consisting of the low start bit, the eight sampled data bits in least-significant-bit-first order, and the high stop bit. Drive tx_ready high while idle and just after edge s+10P-1 during the last stop-bit cycle, and low during every other frame cycle. At edge s+10P accept a new offered byte and start its frame immediately, or enter idle with tx high and tx_ready high. Give synchronous active-high reset priority over acceptance and frame progression, abandon the active frame, and restore tx and tx_ready high after the reset edge. A reset pulse spanning no rising edge has no effect. For xc7a35tcpg236-1 at 100.0 MHz, use an eight-bit shift register to avoid an indexed data-bit multiplexer, a four-bit frame-bit index, and a bit phase counter of ceiling(log2(P)) bits that advances each clock and wraps at P-1. Use the stop-bit phase transition from P-2 to P-1 to assert registered tx_ready for the final stop cycle. Derive the counter width and terminal values from P for every supported integer from 2 to 255. Instantiate this child at P = 16 in the mechanical top.",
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
                "tx_data": 255,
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
              "after_cycles": 160,
              "expected": {
                "tx": 1,
                "tx_ready": 1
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
    "sha256": "d7387215c20d1d936967444fc18bae4f2a4f10221c1c808fed32c953cd93e9ec",
    "truncated": false
  },
  "clock_period_ns": 10.0,
  "declared_latency": {
    "cycles": null,
    "known": false,
    "meaning": "A source annotation declares numeric latency only when present. This known/cycles pair is authoritative for the current top module's annotation requirement. Only known=true requires a matching numeric top annotation. Child typed-module latency does not invent a top annotation for arbitrary aggregate wrappers. When known=false, absence of a top annotation is not a failed or unverifiable criterion. Unannotated numeric latency is UNKNOWN, not zero. Preserve the source's exact observable cycles and registered behavior. Annotation presence or absence alone is not independent proof of behavioral correctness; use the fixed source contract, all defined typed latency/minimum transfer age and deterministic verification, without inventing a numeric requirement.",
    "source_path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\uart_fifo.v",
    "source_sha256": "5e5a3dd026b6a0d57623041b9b12319072f8f3554f228ad2877f2b06c40bafa3"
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
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\inputs\\testbench_path.v",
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
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\synth.tcl",
      "sha256": "5ebb66b4f67c20d174aa828a7f5c8f0606114661603c745037f1aac6603ad744",
      "text": "set_msg_config -id {VRFC 10-3609} -new_severity ERROR\r\nset_msg_config -id {Synth 8-9873} -new_severity ERROR\r\nset_msg_config -id {Designutils 20-1307} -new_severity ERROR\r\nset_msg_config -id {Synth 8-327} -new_severity ERROR\r\nset_msg_config -id {Synth 8-3352} -new_severity ERROR\r\nfile delete -force \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/no_timing_paths.txt\"\r\nset_part xc7a35tcpg236-1\r\nread_verilog \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/uart_fifo.v\"\r\nset fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/timing.xdc\" w]\r\nputs $fp {create_clock -period 10.000 -name clk [get_ports clk]}\r\nclose $fp\r\nread_xdc \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/timing.xdc\"\r\nsynth_design -top uart_fifo -flatten_hierarchy rebuilt \r\nset fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/timing_io.tcl\" w]\r\nputs $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}\r\nputs $fp {set data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]}\r\nputs $fp {if {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}}\r\nputs $fp {if {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}}\r\nclose $fp\r\nsource \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/timing_io.tcl\"\r\nreport_utilization -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/utilization.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/timing.rpt\"\r\nopt_design\r\nplace_design\r\n\r\nroute_design\r\nreport_utilization -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/utilization_routed.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/timing_routed.rpt\"\r\ncatch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/timing_reg2reg.rpt\" } }\r\nreport_design_analysis -logic_level_distribution -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/design_analysis.rpt\"\r\nreport_power -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/power.rpt\"\r\ncatch { report_methodology -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/methodology.rpt\" }\r\ncatch { report_qor_suggestions -file \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/qor_suggestions.rpt\" }\r\nif {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/ar/logs/release-rehold-t3-01/tier3_nj4pqvw0/uart_fifo_build/iter_000/no_timing_paths.txt\" w]; puts $fp \"no_paths period_ns 10.000\"; close $fp }\r\nputs \"SYNTH_COMPLETE\"\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\timing.xdc",
      "sha256": "fa142c09f0fadb5e303ca9fea08c02bc353451533e44aeee9cd9a0231cc8bede",
      "text": "create_clock -period 10.000 -name clk [get_ports clk]\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\timing_io.tcl",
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
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\power.rpt",
      "sha256": "738bdab818f6a2eb8d2b6146a0e9ef35ad2fa065be0d80f29e419ace030056b2"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\timing.rpt",
      "sha256": "8636ec5c3bcca95dae292303fe7191f38881db3763b9e419c87042c23af9f40f"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\timing_reg2reg.rpt",
      "sha256": "2564dc6b5e35ee28ab23b5b907618c3eeee4e462083f8cae57dd7fc934feac05"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\timing_routed.rpt",
      "sha256": "394c4224c6116757d3d44fbdc98fc8ce7686a43a69da8273134ada755cac960b"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\utilization.rpt",
      "sha256": "5a5ec5eb5242eccfb04f47aa0ffb6c3c7672e5fd7020abefa6d0c98033b5c598"
    },
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\utilization_routed.rpt",
      "sha256": "ddb461af58f1593d2906c103244b6ee615442c5e949a48cc6629314934b79a01"
    }
  ],
  "sources": [
    {
      "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\iter_000\\uart_fifo.v",
      "sha256": "5e5a3dd026b6a0d57623041b9b12319072f8f3554f228ad2877f2b06c40bafa3"
    }
  ],
  "testbench": {
    "path": "C:\\Users\\prince.baah\\ar\\logs\\release-rehold-t3-01\\tier3_nj4pqvw0\\uart_fifo_build\\inputs\\testbench_path.v",
    "sha256": "c77a10ce7eb5a023aed43e8142817c7bbe16465ec6f6f81bcb8f8b302c1dd8db"
  },
  "testbench_top": "uart_fifo_tb",
  "top_module": "uart_fifo"
}
```
