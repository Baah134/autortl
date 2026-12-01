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
    "dynamic_power_w": 0.011,
    "ff_pct": 0.021634615384615384,
    "ff_total": 41600,
    "ff_used": 9,
    "lut_pct": 0.03365384615384615,
    "lut_total": 20800,
    "lut_used": 7,
    "reg2reg_wns_ns": 5.343,
    "sim_error": "",
    "sim_passed": true,
    "synth_error": "",
    "timing_met": true,
    "total_power_w": 0.081,
    "whs_ns": 0.135,
    "wns_ns": 0.553
  },
  "build_spec": null,
  "clock_period_ns": 10.0,
  "declared_latency": {
    "cycles": null,
    "known": false,
    "meaning": "A source annotation declares numeric latency only when present. This known/cycles pair is authoritative for the current top module's annotation requirement. Only known=true requires a matching numeric top annotation. Child typed-module latency does not invent a top annotation for arbitrary aggregate wrappers. When known=false, absence of a top annotation is not a failed or unverifiable criterion. Unannotated numeric latency is UNKNOWN, not zero. Preserve the source's exact observable cycles and registered behavior. Annotation presence or absence alone is not independent proof of behavioral correctness; use the fixed source contract, all defined typed latency/minimum transfer age and deterministic verification, without inventing a numeric requirement.",
    "source_path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\pwm.v",
    "source_sha256": "7f66028a00d14286c547c9658beeda29cf4df1850d8c66196fc9e3179bc9d811"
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
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\inputs\\testbench_path.v",
      "sha256": "be26d10bceec77042e908dd2c523112df99b489dc0cf3527035d070d5dffe094"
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
    "top": "pwm"
  },
  "flow_and_constraints": [
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\synth.tcl",
      "sha256": "6eea226c14d4b4b39f412b2a3179957126572ae21d7f78fac98402eee879c05a",
      "text": "set_msg_config -id {VRFC 10-3609} -new_severity ERROR\r\nset_msg_config -id {Synth 8-9873} -new_severity ERROR\r\nset_msg_config -id {Designutils 20-1307} -new_severity ERROR\r\nset_msg_config -id {Synth 8-327} -new_severity ERROR\r\nset_msg_config -id {Synth 8-3352} -new_severity ERROR\r\nfile delete -force \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/no_timing_paths.txt\"\r\nset_part xc7a35tcpg236-1\r\nread_verilog \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/pwm.v\"\r\nset fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/timing.xdc\" w]\r\nputs $fp {create_clock -period 10.000 -name clk [get_ports clk]}\r\nclose $fp\r\nread_xdc \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/timing.xdc\"\r\nsynth_design -top pwm -flatten_hierarchy rebuilt \r\nset fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/timing_io.tcl\" w]\r\nputs $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}\r\nputs $fp {set data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]}\r\nputs $fp {if {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}}\r\nputs $fp {if {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}}\r\nclose $fp\r\nsource \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/timing_io.tcl\"\r\nreport_utilization -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/utilization.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/timing.rpt\"\r\nopt_design\r\nplace_design\r\n\r\nroute_design\r\nreport_utilization -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/utilization_routed.rpt\"\r\nreport_timing_summary -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/timing_routed.rpt\"\r\ncatch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/timing_reg2reg.rpt\" } }\r\nreport_design_analysis -logic_level_distribution -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/design_analysis.rpt\"\r\nreport_power -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/power.rpt\"\r\ncatch { report_methodology -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/methodology.rpt\" }\r\ncatch { report_qor_suggestions -file \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/qor_suggestions.rpt\" }\r\nif {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open \"C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t1-05/tier1_r0uxtkvq/pwm/iter_000/no_timing_paths.txt\" w]; puts $fp \"no_paths period_ns 10.000\"; close $fp }\r\nputs \"SYNTH_COMPLETE\"\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\timing.xdc",
      "sha256": "fa142c09f0fadb5e303ca9fea08c02bc353451533e44aeee9cd9a0231cc8bede",
      "text": "create_clock -period 10.000 -name clk [get_ports clk]\r\n",
      "truncated": false
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\timing_io.tcl",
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
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\power.rpt",
      "sha256": "2df44723d824d37cf83da564c493437488beb90f0d0737406edf24d094f0f0c8"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\timing.rpt",
      "sha256": "ed1736005b30c1d30a51367f0211a2b6f7f5b9b219e8dde1498674186c723713"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\timing_reg2reg.rpt",
      "sha256": "c21c5d6295a405be8bf2c50ffde478cfe760f94239cf665accfc8d8bd4ded55d"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\timing_routed.rpt",
      "sha256": "9cd13dae98f1bb63e645d53513cf00bdc2a873546f3e63ff521922f65cbb49f0"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\utilization.rpt",
      "sha256": "b3037bdfd32595cdf73c8d8193448f7519853b1fea9dd76a6db6c6c0f8bc0e1f"
    },
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\utilization_routed.rpt",
      "sha256": "3d5ecebe7b4babc66b2f5ffc5a1369309b5809d5e4b1136d9fd438ae48873746"
    }
  ],
  "sources": [
    {
      "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\iter_000\\pwm.v",
      "sha256": "7f66028a00d14286c547c9658beeda29cf4df1850d8c66196fc9e3179bc9d811"
    }
  ],
  "testbench": {
    "path": "C:\\Users\\prince.baah\\Downloads\\autortl-work\\.claude\\worktrees\\funny-cohen-818d66\\logs\\release-rehold-t1-05\\tier1_r0uxtkvq\\pwm\\inputs\\testbench_path.v",
    "sha256": "be26d10bceec77042e908dd2c523112df99b489dc0cf3527035d070d5dffe094"
  },
  "testbench_top": "pwm_tb",
  "top_module": "pwm"
}
```
