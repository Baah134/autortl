# Fixed optimization contract

This contract is rendered by the harness from immutable run evidence. Planner, generator and evaluator cannot amend its requirements.

## Behavioral obligations

The complete resolved typed build specification below is the behavioral authority. Preserve all defined behavior, supported parameter semantics, reset priority, observable cycles, latency, throughput, flags and handshakes. Preserve top ports and parameter defaults. Explicitly unspecified cases remain unspecified: do not impose blanket equality to incidental frozen implementation values in those cases, including invalid output payload when the spec leaves it unspecified. This does not relax specified valid payloads, transfers or cycle behavior. Source hashes identify the measured implementation, not additional semantic obligations. No new pipeline stages, extra cycles, interfaces or invented thresholds.

## Edit boundary

The editable source is one unit holding every generated child module (cmd_router_core) and the top cmd_router, children first and top last; no frozen companion is compiled beside it. Only the top cmd_router carries the interface contract: its name, ports, parameters and defaults, reset, clocking, latency annotation rule and every observable cycle at its ports are fixed. Child module names, ports and boundaries are internal and may change while the top's contract holds. Every candidate must define cmd_router. Every candidate is verified by the trusted integration testbench below and every other gate. The per-child generated oracles and testbenches verified the baseline children only; they are not evidence for changed children and must not be cited as such. Typed child contracts in the build spec describe the baseline decomposition; their composed behavior at the top's ports remains mandatory. Their latency fields and annotations bind nothing on their own: a child module needs no // @latency annotation, and a missing or changed child annotation is never a failed criterion (evaluator_requires_child_latency_annotation).

## Implementation flow

Mode out_of_context, fixed by the harness. Out-of-context implementation (chip_top_flow_for_soc_block): the top is a block inside a larger design, synthesized with synth_design -mode out_of_context and placed and routed without I/O buffers or package pins. clk is constrained at the target period and modeled as driven by a global clock buffer (HD.CLK_SRC). Data ports have no input or output delay and no pad delay, so they are unconstrained I/O; the routed WNS and WHS, and timing acceptance, cover the internal clocked paths only, and combinational logic between a port and its first or last register is not timed. Utilization excludes I/O buffers.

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
    "dynamic_power_w": 0.001,
    "ff_pct": 0.12980769230769232,
    "ff_total": 41600,
    "ff_used": 54,
    "lut_pct": 0.16826923076923078,
    "lut_total": 20800,
    "lut_used": 35,
    "reg2reg_wns_ns": 6.451,
    "sim_error": "",
    "sim_passed": true,
    "synth_error": "",
    "timing_met": true,
    "total_power_w": 0.069,
    "whs_ns": 0.185,
    "wns_ns": 6.451
  },
  "build_spec": {
    "authority": "Complete resolved typed build contract. Defined behavior is mandatory; explicitly unspecified cases remain unspecified. Frozen implementation identities do not turn incidental values in unspecified cases into requirements.",
    "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\design_spec.json",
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
          "name": "cmd_data",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 8
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "cmd_valid",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "cmd_ready",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "rsp_data",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 8
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "rsp_valid",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "rsp_ready",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "crc_data",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 8
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "crc_last",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "crc_valid",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "crc_ready",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "crc_result",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 16
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "crc_result_last",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "crc_result_valid",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "crc_result_ready",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "fir_sample",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 16
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "fir_valid",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "fir_ready",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "fir_result",
          "packed_dimensions": null,
          "protocol": "none",
          "signed": false,
          "width": 16
        },
        {
          "clock_domain": "clk",
          "direction": "input",
          "name": "fir_result_valid",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        },
        {
          "clock_domain": "clk",
          "direction": "output",
          "name": "fir_result_ready",
          "packed_dimensions": null,
          "protocol": "valid_ready",
          "signed": false,
          "width": 1
        }
      ],
      "modules": [
        {
          "behavior": "Command router between a byte stream from a host and two compute cores, with a byte stream of replies back. All transfers use valid/ready: a transfer happens at a rising clk edge exactly when valid && ready before that edge and rst is low. COMMANDS: the host sends commands on cmd_data/cmd_valid/cmd_ready. Every command is exactly three bytes, in order OP, A, B; the router counts accepted bytes, so the framing never depends on OP. REPLIES: for each command the router sends one reply on rsp_data/rsp_valid/rsp_ready, replies in command order, with no other bytes. OP = 0x01 (CRC): the router makes one transfer to the CRC core with crc_data = A and crc_last = 1 if B != 0 else 0 (any nonzero B sets it), waits for the one CRC result transfer (crc_result, crc_result_last), and replies 4 bytes: 0x01, crc_result[7:0], crc_result[15:8], {7'b0, crc_result_last}. OP = 0x02 (FIR): one transfer to the FIR core with fir_sample = {B, A} (A is the least significant byte), waits for the one FIR result transfer (fir_result), and replies 3 bytes: 0x02, fir_result[7:0], fir_result[15:8]. Any other OP (0x00, 0x03..0xFF): no core transfer; the reply is 2 bytes: 0xEE, OP. Result bytes are the values captured at the result transfer. ONE COMMAND AT A TIME: a core request transfer (crc or fir) for a command may happen only at or after the edge at which the last reply byte of every earlier command transfers, and a router never makes more core request transfers than commands with OP 0x01/0x02. The router may accept bytes of later commands early. Each core returns exactly one result per request, in order; the router must accept a pending result eventually (crc_result_ready / fir_result_ready may be high at any time, and a result transfer only counts when its valid is high). HANDSHAKE RULES for the router's outputs: once rsp_valid, crc_valid or fir_valid is high and its ready is low at an edge, after that edge the valid stays high and its data (rsp_data; crc_data and crc_last; fir_sample) stays the same until the transfer; a valid must not depend combinationally on its own ready. cmd_ready, crc_result_ready and fir_result_ready may depend on state. The router must make progress: with the host and cores responsive, every command eventually gets its full reply. RESET: synchronous active-high rst at a rising edge discards any partly received command, any pending request or result and any reply not yet sent; after that edge rsp_valid, crc_valid and fir_valid are 0 and the next accepted cmd byte is an OP. On the board the cores share the same rst. rst has no effect between edges. Control outputs must never be X after the first reset edge. Example: the bytes 01 31 00 make one CRC request with crc_data = 0x31, crc_last = 0; if the core returns crc_result = 0xC782, crc_result_last = 0, the reply is 01 82 C7 00. The bytes 02 34 12 make a FIR request with fir_sample = 0x1234; a result 0xBEEF gives the reply 02 EF BE. The bytes 7F 00 00 give the reply EE 7F. This is a block of a larger design (out of context): the trusted testbench models the cores with random latency and random backpressure, and checks the reply stream, the core requests and the handshake rules after every edge. The top cmd_router has exactly these ports and this behavior; the trusted testbench instantiates and checks the top only.",
          "clock_domains": [
            "clk"
          ],
          "compare_mode": "scoreboard",
          "examples": [],
          "golden_model": "",
          "interface_signature": null,
          "latency": 1,
          "latency_known": true,
          "name": "cmd_router_core",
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
              "name": "cmd_data",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 8
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "cmd_valid",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "cmd_ready",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "rsp_data",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 8
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "rsp_valid",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "rsp_ready",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "crc_data",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 8
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "crc_last",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "crc_valid",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "crc_ready",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "crc_result",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 16
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "crc_result_last",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "crc_result_valid",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "crc_result_ready",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "fir_sample",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 16
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "fir_valid",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "fir_ready",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "fir_result",
              "packed_dimensions": null,
              "protocol": "none",
              "signed": false,
              "width": 16
            },
            {
              "clock_domain": "clk",
              "direction": "input",
              "name": "fir_result_valid",
              "packed_dimensions": null,
              "protocol": "valid_ready",
              "signed": false,
              "width": 1
            },
            {
              "clock_domain": "clk",
              "direction": "output",
              "name": "fir_result_ready",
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
      "top_name": "cmd_router"
    },
    "sha256": "a7513252e09ac9b32ad6d246f315aa64c5a2bb5cbaae154ed5e43cdab1329003",
    "truncated": false
  },
  "clock_period_ns": 10.0,
  "declared_latency": {
    "cycles": 1,
    "known": true,
    "meaning": "A source annotation declares numeric latency only when present. This known/cycles pair is authoritative for the current top module's annotation requirement. Only known=true requires a matching numeric top annotation. Child typed-module latency does not invent a top annotation for arbitrary aggregate wrappers. When known=false, absence of a top annotation is not a failed or unverifiable criterion. Unannotated numeric latency is UNKNOWN, not zero. Preserve the source's exact observable cycles and registered behavior. Annotation presence or absence alone is not independent proof of behavioral correctness; use the fixed source contract, all defined typed latency/minimum transfer age and deterministic verification, without inventing a numeric requirement.",
    "source_path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\cmd_router.v",
    "source_sha256": "efa313adc23de3fc83bee4969a56b1fff5c69ec711e3bed2e2791ddf48852c7a"
  },
  "edit_scope": {
    "children": [
      "cmd_router_core"
    ],
    "mode": "whole_design",
    "reason": "The supplied testbench instantiates the top cmd_router and is the trusted integration authority, so every generated child module and the mechanical top form one editable unit verified through the top. Per-child generated oracles and testbenches verified the baseline children only and are not evidence for changed children.",
    "testbench_modules": [],
    "top": "cmd_router"
  },
  "execution_context": {
    "dependencies": [],
    "implementation": "out_of_context",
    "part": "xc7a35tcpg236-1",
    "period_ns": 10.0,
    "promotions": {
      "Designutils 20-1307": "ERROR",
      "Synth 8-327": "ERROR",
      "Synth 8-3352": "ERROR",
      "Synth 8-9873": "ERROR",
      "VRFC 10-3609": "ERROR"
    },
    "synthesis_template": "e615255b99d0c19fdcd48b2bdabf8cfd7f5c91e505a253669907862df0234e97",
    "tb": {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\inputs\\testbench_path.v",
      "sha256": "f2ac74ed887cbb1c4321e88f18cf52d6135bb0663cf29bf00b8875a66890eed0"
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
    "top": "cmd_router"
  },
  "flow_and_constraints": [
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\synth.tcl",
      "sha256": "91931b92e83eb6f11348c961bb89716b5e450534b87b7e0f1111b86b442b4ffe",
      "text": "set_msg_config -id {VRFC 10-3609} -new_severity ERROR\r\nset_msg_config -id {Synth 8-9873} -new_severity ERROR\r\nset_msg_config -id {Designutils 20-1307} -new_severity ERROR\r\nset_msg_config -id {Synth 8-327} -new_severity ERROR\r\nset_msg_config -id {Synth 8-3352} -new_severity ERROR\r\nfile delete -force \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/no_timing_paths.txt\"\r\nset_part xc7a35tcpg236-1\r\nread_verilog \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/cmd_router.v\"\r\nset fp [open \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/timing.xdc\" w]\r\nputs $fp {create_clock -period 10.000 -name clk [get_ports clk]}\r\nputs $fp {set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]}\r\nclose $fp\r\nread_xdc \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/timing.xdc\"\r\nsynth_design -top cmd_router -flatten_hierarchy rebuilt -mode out_of_context \r\nset fp [open \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/timing_virtual.tcl\" w]\r\nputs $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}\r\nputs $fp {set regs [all_registers]; if {[llength $regs] == 0 || [llength [get_timing_paths -quiet -from $regs -to $regs -max_paths 1]] == 0} {set data_inputs [get_ports -quiet -filter {DIRECTION == IN && NAME != clk}]; if {[llength $data_inputs] > 0} {set_input_delay -clock clk 0.000 $data_inputs; if {[llength $regs] > 0} {set_false_path -hold -from $data_inputs -to $regs}}; if {[llength [all_outputs]] > 0} {set_output_delay -clock clk 0.000 [all_outputs]}; set autortl_ports_timed 1}}\r\nclose $fp\r\nsource \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/timing_virtual.tcl\"\r\nreport_utilization -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/utilization.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/timing.rpt\"\r\nopt_design\r\nif {[llength [get_cells -quiet -hierarchical -filter {IS_PRIMITIVE}]] == 0} {\r\n    report_utilization -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/utilization_routed.rpt\"\r\n    report_timing_summary -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/timing_routed.rpt\"\r\n    if {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/no_timing_paths.txt\" w]; puts $fp \"empty_netlist period_ns 10.000\"; close $fp }\r\n    puts \"SYNTH_COMPLETE\"\r\n    exit 0\r\n}\r\nplace_design\r\n\r\nroute_design\r\nreport_utilization -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/utilization_routed.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/timing_routed.rpt\"\r\ncatch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/timing_reg2reg.rpt\" } }\r\nreport_design_analysis -logic_level_distribution -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/design_analysis.rpt\"\r\nreport_power -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/power.rpt\"\r\ncatch { report_methodology -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/methodology.rpt\" }\r\n# report_qor_suggestions crashes Vivado 2025.2 (EXCEPTION_ACCESS_VIOLATION) once the\r\n# port guard above set an input-hold false path; it is advisory, so skip it then.\r\nif {![info exists autortl_ports_timed]} { catch { report_qor_suggestions -file \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/qor_suggestions.rpt\" } }\r\nif {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/p0/logs/p1/build-02/iter_000/no_timing_paths.txt\" w]; puts $fp \"no_paths period_ns 10.000\"; close $fp }\r\nputs \"SYNTH_COMPLETE\"\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\timing.xdc",
      "sha256": "64b6a06a567f5142e3b71c9ec44440c46d1ff02057a9207ab3820113a8e3e958",
      "text": "create_clock -period 10.000 -name clk [get_ports clk]\r\nset_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]\r\n",
      "truncated": false
    }
  ],
  "implementation": {
    "meaning": "Out-of-context implementation (chip_top_flow_for_soc_block): the top is a block inside a larger design, synthesized with synth_design -mode out_of_context and placed and routed without I/O buffers or package pins. clk is constrained at the target period and modeled as driven by a global clock buffer (HD.CLK_SRC). Data ports have no input or output delay and no pad delay, so they are unconstrained I/O; the routed WNS and WHS, and timing acceptance, cover the internal clocked paths only, and combinational logic between a port and its first or last register is not timed. Utilization excludes I/O buffers.",
    "mode": "out_of_context"
  },
  "part": "xc7a35tcpg236-1",
  "report_manifest": [
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\power.rpt",
      "sha256": "92477b95b16fe7b6842d835b5cfeac0371037a17a6943f2793a5edd4b119d9c0"
    },
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\timing.rpt",
      "sha256": "6ae2012d04ff14c95ed0176677c29fe2ba76956cacc79d11e8adfaa6542c5302"
    },
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\timing_reg2reg.rpt",
      "sha256": "b4f46e8a9a09f4af9a34a06d75a02dd17c871217295874b4fe3d9127dc54525a"
    },
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\timing_routed.rpt",
      "sha256": "20854a095ee5c5871ecd4528c599bc158a3d408b6c4667da4e074a140299bf52"
    },
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\utilization.rpt",
      "sha256": "af91562c01b5fbb7a33f03c626dd3e126493e3cee4c09235fca2a4c28d5184f8"
    },
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\utilization_routed.rpt",
      "sha256": "cef057dee4174731df07a88b7db7aefbbeb48a73ad0ae0895e05017c0995fde0"
    }
  ],
  "sources": [
    {
      "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\iter_000\\cmd_router.v",
      "sha256": "efa313adc23de3fc83bee4969a56b1fff5c69ec711e3bed2e2791ddf48852c7a"
    }
  ],
  "testbench": {
    "path": "C:\\Users\\prince.baah\\p0\\logs\\p1\\build-02\\inputs\\testbench_path.v",
    "sha256": "f2ac74ed887cbb1c4321e88f18cf52d6135bb0663cf29bf00b8875a66890eed0"
  },
  "testbench_top": "cmd_router_tb",
  "top_module": "cmd_router"
}
```
