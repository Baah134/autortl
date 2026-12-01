set_msg_config -id {VRFC 10-3609} -new_severity ERROR
set_msg_config -id {Synth 8-9873} -new_severity ERROR
set_msg_config -id {Designutils 20-1307} -new_severity ERROR
set_msg_config -id {Synth 8-327} -new_severity ERROR
set_msg_config -id {Synth 8-3352} -new_severity ERROR
file delete -force "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/no_timing_paths.txt"
set_part xc7a35tcpg236-1
read_verilog "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/sync_fifo.v"
set fp [open "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/timing.xdc" w]
puts $fp {create_clock -period 10.000 -name clk [get_ports clk]}
close $fp
read_xdc "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/timing.xdc"
synth_design -top sync_fifo -flatten_hierarchy rebuilt 
set fp [open "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/timing_io.tcl" w]
puts $fp {if {[llength [get_clocks -quiet]] == 0} {create_clock -period 10.000 -name clk}}
puts $fp {set data_inputs [get_ports -filter {DIRECTION == IN && NAME != clk}]}
puts $fp {if {[llength $data_inputs] > 0} {set_input_delay -clock clk -max 0.000 $data_inputs; set_input_delay -clock clk -min 0.000 $data_inputs}}
puts $fp {if {[llength [all_outputs]] > 0} {set_output_delay -clock clk -max 0.000 [all_outputs]; set_output_delay -clock clk -min 0.000 [all_outputs]}}
close $fp
source "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/timing_io.tcl"
report_utilization -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/utilization.rpt"
report_timing_summary -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/timing.rpt"
opt_design
place_design

route_design
report_utilization -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/utilization_routed.rpt"
report_timing_summary -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/timing_routed.rpt"
catch { if {[llength [all_registers]] > 0} { report_timing -from [all_registers] -to [all_registers] -max_paths 1 -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/timing_reg2reg.rpt" } }
report_design_analysis -logic_level_distribution -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/design_analysis.rpt"
report_power -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/power.rpt"
catch { report_methodology -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/methodology.rpt" }
catch { report_qor_suggestions -file "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/qor_suggestions.rpt" }
if {[llength [get_timing_paths -quiet -max_paths 1]] == 0} { set fp [open "C:/Users/prince.baah/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66/logs/release-rehold-t2-02/tier2_9qshkcy5/sync_fifo_build/iter_001/doctor_rtl_surgery_trial/no_timing_paths.txt" w]; puts $fp "no_paths period_ns 10.000"; close $fp }
puts "SYNTH_COMPLETE"
