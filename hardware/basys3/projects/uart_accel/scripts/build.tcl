# Non-project implementation and bitstream for the UART command accelerator.
#   vivado -mode batch -nojournal -source scripts/build.tcl -tclargs [router.v] [out_dir]
# router.v defaults to rtl/cmd_router.v (the harness-built router), out_dir to build/.
set root [file normalize [file join [file dirname [info script]] ..]]
set basys [file normalize [file join $root .. ..]]
set repo  [file normalize [file join $basys .. ..]]
set router [expr {[llength $argv] >= 1 ? [file normalize [lindex $argv 0]] : "$root/rtl/cmd_router.v"}]
set out    [expr {[llength $argv] >= 2 ? [file normalize [lindex $argv 1]] : "$root/build"}]
file mkdir $out

read_verilog [list \
    $basys/uart_echo/rtl/uart_rx.v \
    $basys/uart_echo/rtl/uart_tx.v \
    $basys/harness_winners/rtl/shell_fifo.v \
    $repo/evidence/2026-10-30/explore-tier4-02/run/crc16_stream_build/crc16_stream_best.v \
    $repo/evidence/2026-11-02/fir16-ooc-02/run/fir16_sym_best.v \
    $router \
    $root/rtl/uart_accel_top.v]
read_xdc $root/constraints/uart_accel.xdc

synth_design -top uart_accel_top -part xc7a35tcpg236-1
opt_design
place_design
route_design

report_timing_summary -file $out/timing_summary.rpt
report_utilization    -file $out/utilization.rpt
report_utilization -hierarchical -file $out/utilization_hier.rpt
report_drc            -file $out/drc.rpt
foreach cell {u_router u_crc u_fir} {
    set inst [get_cells -quiet $cell]
    if {[llength $inst] != 1} { error "instance $cell not found in the routed design" }
    report_utilization -cells $inst -file $out/utilization_$cell.rpt
}

set wns [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -setup]]
set whs [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -hold]]
puts "RESULT: setup WNS $wns ns, hold WHS $whs ns"
if {$wns < 0 || $whs < 0} { error "timing not met" }

write_bitstream -force $out/uart_accel.bit
puts "RESULT: bitstream $out/uart_accel.bit"
