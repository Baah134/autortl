# Fixed optimization contract

This contract is rendered by the harness from immutable run evidence. Planner, generator and evaluator cannot amend its requirements.

## Behavioral obligations

Preserve the frozen source's ports, names, directions, widths, parameters and parameter defaults. Preserve reset polarity, synchronous/asynchronous behavior, priority, state initialization and every observable cycle of latency, throughput, flags and handshakes, including disabled cycles. Preserve supported parameter behavior and high-bit semantics. No new pipeline stages, extra clock cycles, interfaces or invented thresholds. Standalone optimization has no typed build spec exception: do not infer unspecified behavior merely from missing test coverage.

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
    "dynamic_power_w": 0.04,
    "ff_pct": 0.019230769230769232,
    "ff_total": 41600,
    "ff_used": 8,
    "lut_pct": 0.038461538461538464,
    "lut_total": 20800,
    "lut_used": 8,
    "reg2reg_wns_ns": null,
    "sim_error": "",
    "sim_passed": true,
    "synth_error": "",
    "timing_met": true,
    "total_power_w": 0.111,
    "whs_ns": 0.052,
    "wns_ns": 0.579
  },
  "build_spec": null,
  "clock_period_ns": 10.0,
  "declared_latency": {
    "cycles": null,
    "known": false,
    "meaning": "A source annotation declares numeric latency only when present. This known/cycles pair is authoritative for the current top module's annotation requirement. Only known=true requires a matching numeric top annotation. Child typed-module latency does not invent a top annotation for arbitrary aggregate wrappers. When known=false, absence of a top annotation is not a failed or unverifiable criterion. Unannotated numeric latency is UNKNOWN, not zero. Preserve the source's exact observable cycles and registered behavior. Annotation presence or absence alone is not independent proof of behavioral correctness; use the fixed source contract, all defined typed latency/minimum transfer age and deterministic verification, without inventing a numeric requirement.",
    "source_path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\mux4.v",
    "source_sha256": "7f31b3aeb770130ce153c3373c7cc17a590bcc0d379f8c5304b29d3c9a48c5e6"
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
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\inputs\\testbench_path.v",
      "sha256": "ca6f770b2e2b1d797e3aa57828d5d344d885a7851ae8415b47fa26f675c1df4d"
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
    "top": "mux4"
  },
  "flow_and_constraints": [
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\synth.tcl",
      "sha256": "449b71786f167747fcd8ede4b2e48f1c3dc64bfb5a8f09275aa66d9ce1bfd53b",
      "text": "set_msg_config -id {VRFC 10-3609} -new_severity ERROR\r\nset_msg_config -id {Synth 8-9873} -new_severity ERROR\r\nset_msg_config -id {Designutils 20-1307} -new_severity ERROR\r\nset_msg_config -id {Synth 8-327} -new_severity ERROR\r\nset_msg_config -id {Synth 8-3352} -new_severity ERROR\r\nfile delete -force \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/no_timing_paths.txt\"\r\nset_part xc7a35tcpg236-1\r\nread_verilog \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/mux4.v\"\r\nset fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/timing.xdc\" w]\r\nputs $fp {create_clock -period 10.000 -name clk [get_ports clk]}\r\nclose $fp\r\nread_xdc \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/timing.xdc\"\r\nsynth_design -top mux4 -flatten_hierarchy rebuilt \r\nset fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/timing_io.tcl\" w]\r\nputs $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}\r\nputs $fp {set data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]}\r\nputs $fp {if {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}}\r\nputs $fp {if {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}}\r\nclose $fp\r\nsource \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/timing_io.tcl\"\r\nreport_utilization -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/utilization.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/timing.rpt\"\r\nopt_design\r\nplace_design\r\n\r\nroute_design\r\nreport_utilization -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/utilization_routed.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/timing_routed.rpt\"\r\ncatch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/timing_reg2reg.rpt\" } }\r\nreport_design_analysis -logic_level_distribution -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/design_analysis.rpt\"\r\nreport_power -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/power.rpt\"\r\ncatch { report_methodology -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/methodology.rpt\" }\r\ncatch { report_qor_suggestions -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/qor_suggestions.rpt\" }\r\nif {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t0-02/tier0_ylrja08x/mux4/iter_000/no_timing_paths.txt\" w]; puts $fp \"no_paths period_ns 10.000\"; close $fp }\r\nputs \"SYNTH_COMPLETE\"\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\timing.xdc",
      "sha256": "fa142c09f0fadb5e303ca9fea08c02bc353451533e44aeee9cd9a0231cc8bede",
      "text": "create_clock -period 10.000 -name clk [get_ports clk]\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\timing_io.tcl",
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
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\power.rpt",
      "sha256": "b33fce84f8208a3cdac162bfc7900f25ddedd5e546c43a4b594faeb7f206a206"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\timing.rpt",
      "sha256": "5f9f7be8e3b1fcb098a00e58cb13e037cfe38af004aace593db9417b0fac4f90"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\timing_reg2reg.rpt",
      "sha256": "2a0a72616673c70c0468185fa8f56e1fe171745b87bf1fa116229a9d5be7db7f"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\timing_routed.rpt",
      "sha256": "0438782a6a1fc5c2e70d6b4b55e9328c7f9100a7545d4b3db23e8d9a6de31a60"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\utilization.rpt",
      "sha256": "39383629a79c21ef02585898b94ac79bdd8a4ac918390d0fc176b252d8cb13bf"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\utilization_routed.rpt",
      "sha256": "a7080e35e6d26670b64fc7f3c053ec88e8ed08202fc368295a7efd21008f28a7"
    }
  ],
  "sources": [
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\iter_000\\mux4.v",
      "sha256": "7f31b3aeb770130ce153c3373c7cc17a590bcc0d379f8c5304b29d3c9a48c5e6"
    }
  ],
  "testbench": {
    "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t0-02\\tier0_ylrja08x\\mux4\\inputs\\testbench_path.v",
    "sha256": "ca6f770b2e2b1d797e3aa57828d5d344d885a7851ae8415b47fa26f675c1df4d"
  },
  "testbench_top": "mux4_tb",
  "top_module": "mux4"
}
```
