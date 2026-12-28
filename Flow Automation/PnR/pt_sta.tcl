set _script_dir [file dirname [file normalize [info script]]]
cd $_script_dir

set design       "transceiver_top"
set netlist_file "./output/${design}_icc_nopg.v"
set cons_file    "../synthesis/output/${design}.sdc"
set SC_LIB_ROOT "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
if {[info exists ::env(SC_LIB_ROOT)] && $::env(SC_LIB_ROOT) ne ""} {
    set SC_LIB_ROOT [file normalize $::env(SC_LIB_ROOT)]
}
set LIB_PATH [file join $SC_LIB_ROOT lib Front_End Liberty NLDM]

sh rm -rf pt_reports
sh mkdir pt_reports

set sum_file "./pt_reports/${design}_summary.rpt"
set fp [open $sum_file w]
puts $fp [format "%-14s | %-10s | %-12s | %-8s | %-12s | %-8s" \
    "Corner" "OpCond" "Setup Slack" "Status" "Hold Slack" "Status"]
puts $fp [string repeat "-" 78]

set corners {
    ss0p95v125c   NangateOpenCellLibrary_ss0p95v125c.db   slow       ./output/transceiver_top.spef.max
    ss0p95vn40c   NangateOpenCellLibrary_ss0p95vn40c.db   worst_low  ./output/transceiver_top.spef.max
    tt1p1v25c     NangateOpenCellLibrary_tt1p1v25c.db     typical    ./output/transceiver_top.spef.max
    ff1p25v0c     NangateOpenCellLibrary_ff1p25v0c.db     fast       ./output/transceiver_top.spef.min
    ff1p25vn40c   NangateOpenCellLibrary_ff1p25vn40c.db   low_temp   ./output/transceiver_top.spef.min
}

foreach {tag db_file op_cond spef_file} $corners {

    if {[sizeof_collection [get_designs -quiet *]] > 0} {
        remove_design -all
    }

    set search_path    [list . $LIB_PATH]
    set target_library [list $db_file]
    set link_library   [list * $db_file]

    read_verilog $netlist_file
    current_design $design
    link_design

    set_operating_conditions $op_cond

    read_parasitics -format spef $spef_file

    read_sdc $cons_file
    set_propagated_clock [all_clocks]

    check_timing -verbose > ./pt_reports/${design}_${tag}_check_timing.rpt
    report_timing -delay_type max -max_paths 10 -slack_lesser_than 10 > ./pt_reports/${design}_${tag}_setup.rpt
    report_timing -delay_type min -max_paths 10 -slack_lesser_than 10 > ./pt_reports/${design}_${tag}_hold.rpt

    set setup_path [get_timing_paths -delay_type max -max_paths 1]
    if {[sizeof_collection $setup_path] > 0} {
        set setup_slack  [get_attribute $setup_path slack]
        set setup_status [expr {$setup_slack >= 0 ? "MET" : "VIOLATED"}]
        set setup_str    [format "%.4f ns" $setup_slack]
    } else {
        set setup_str    "N/A"
        set setup_status "NO_PATH"
    }

    set hold_path [get_timing_paths -delay_type min -max_paths 1]
    if {[sizeof_collection $hold_path] > 0} {
        set hold_slack  [get_attribute $hold_path slack]
        set hold_status [expr {$hold_slack >= 0 ? "MET" : "VIOLATED"}]
        set hold_str    [format "%.4f ns" $hold_slack]
    } else {
        set hold_str    "N/A"
        set hold_status "NO_PATH"
    }

    puts $fp [format "%-14s | %-10s | %-12s | %-8s | %-12s | %-8s" \
        $tag $op_cond $setup_str $setup_status $hold_str $hold_status]

}

close $fp

puts "\n=== Multi-Corner STA Summary ==="
set fp_read [open $sum_file r]
puts [read $fp_read]
close $fp_read

exit

