# Synthesis, place, route and timing reports for one lab. No bitstream is written.
#   vivado -mode batch -source vivado/build.tcl -tclargs 04_Vending_Machine out

lassign $argv lab out

# Top module, and the number of flops its RTL describes
array set design {
    01_LED_Blink              {led_blink   34}
    02_7Segment_Counter       {counter_top 74}
    03_Button_UpDown_Counter  {updown_top  89}
    04_Vending_Machine        {vending_top 168}
}
lassign $design($lab) top flops
set root [file normalize [file join [file dirname [info script]] ..]]
set dir  [file normalize [file join $out $lab]]
file mkdir $dir

read_verilog [glob $root/common/*.v $root/$lab/*.v]
read_xdc $root/$lab/constraints.xdc
synth_design -top $top -part xc7z020clg400-1
opt_design
place_design
route_design

# Timing can pass on a netlist that has lost logic, so count the flops first.
set found [llength [all_registers -edge_triggered]]
if {$found != $flops} {
    error "$lab has $found flops after routing, but its RTL describes $flops"
}

report_timing_summary -file $dir/timing_summary.rpt
report_utilization    -file $dir/utilization.rpt
report_methodology    -file $dir/methodology.rpt
report_drc            -file $dir/drc.rpt

# One line per endpoint
set csv [open $dir/slack.csv w]
puts $csv "check,group,slack_ns,levels,startpoint,endpoint"
foreach check {setup hold} {
    foreach path [get_timing_paths -$check -max_paths 5000 -nworst 1] {
        puts $csv [join [list $check \
            [get_property GROUP $path] [get_property SLACK $path] [get_property LOGIC_LEVELS $path] \
            [get_property STARTPOINT_PIN $path] [get_property ENDPOINT_PIN $path]] ,]
    }
}
close $csv
