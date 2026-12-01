set_msg_config -id {VRFC 10-3609} -new_severity ERROR
set_msg_config -id {Synth 8-9873} -new_severity ERROR
set_msg_config -id {Designutils 20-1307} -new_severity ERROR
set_msg_config -id {Synth 8-327} -new_severity ERROR
set_msg_config -id {Synth 8-3352} -new_severity ERROR
file delete -force "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/no_timing_paths.txt"
set_part xc7a35tcpg236-1
read_verilog "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/fir8.v"
set fp [open "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/timing.xdc" w]
puts $fp {create_clock -period 6.667 -name clk [get_ports clk]}
puts $fp {set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]}
close $fp
read_xdc "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/timing.xdc"
synth_design -top fir8 -flatten_hierarchy rebuilt -mode out_of_context 
set fp [open "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/timing_virtual.tcl" w]
puts $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 6.667 -name clk}}
puts $fp {set regs [all_registers]; if {[llength $regs] == 0 || [llength [get_timing_paths -quiet -from $regs -to $regs -max_paths 1]] == 0} {set data_inputs [get_ports -quiet -filter {DIRECTION == IN && NAME != clk}]; if {[llength $data_inputs] > 0} {set_input_delay -clock clk 0.000 $data_inputs; if {[llength $regs] > 0} {set_false_path -hold -from $data_inputs -to $regs}}; if {[llength [all_outputs]] > 0} {set_output_delay -clock clk 0.000 [all_outputs]}; set autortl_ports_timed 1}}
close $fp
source "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/timing_virtual.tcl"
report_utilization -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/utilization.rpt"
report_timing_summary -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/timing.rpt"
opt_design
if {[llength [get_cells -quiet -hierarchical -filter {IS_PRIMITIVE}]] == 0} {
    report_utilization -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/utilization_routed.rpt"
    report_timing_summary -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/timing_routed.rpt"
    if {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/no_timing_paths.txt" w]; puts $fp "empty_netlist period_ns 6.667"; close $fp }
    puts "SYNTH_COMPLETE"
    exit 0
}
place_design

route_design
report_utilization -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/utilization_routed.rpt"
report_timing_summary -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/timing_routed.rpt"
catch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/timing_reg2reg.rpt" } }
report_design_analysis -logic_level_distribution -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/design_analysis.rpt"
report_power -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/power.rpt"
catch { report_methodology -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/methodology.rpt" }
# report_qor_suggestions crashes Vivado 2025.2 (EXCEPTION_ACCESS_VIOLATION) once the
# port guard above set an input-hold false path; it is advisory, so skip it then.
if {![info exists autortl_ports_timed]} { catch { report_qor_suggestions -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/qor_suggestions.rpt" } }
if {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/fir8/iter_003/doctor_rtl_surgery_trial/no_timing_paths.txt" w]; puts $fp "no_paths period_ns 6.667"; close $fp }
puts "SYNTH_COMPLETE"
