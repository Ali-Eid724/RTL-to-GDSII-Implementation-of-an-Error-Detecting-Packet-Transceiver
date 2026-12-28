set _script_dir [file dirname [file normalize [info script]]]
cd $_script_dir

set design       "transceiver_top"
set netlist_file "../synthesis/output/transceiver_top.v"
set cons_file    "../synthesis/output/transceiver_top.sdc"
set clean_sdc    "./clean_top.sdc"
set rpt_dir      "./reports"
set SC_LIB_ROOT "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
if {[info exists ::env(SC_LIB_ROOT)] && $::env(SC_LIB_ROOT) ne ""} {
    set SC_LIB_ROOT [file normalize $::env(SC_LIB_ROOT)]
}
set lib_dir [file join $SC_LIB_ROOT lib Front_End Liberty NLDM]

set local_net "/tmp/${design}_sta.v"
file copy -force $netlist_file $local_net

set corners {
    ss0p95v125c  NangateOpenCellLibrary_ss0p95v125c.db   NangateOpenCellLibrary_ss0p95v125c  slow
    ss0p95vn40c  NangateOpenCellLibrary_ss0p95vn40c.db   NangateOpenCellLibrary_ss0p95vn40c  worst_low
    tt1p1v25c    NangateOpenCellLibrary_tt1p1v25c.db     NangateOpenCellLibrary_tt1p1v25c    typical
    ff1p25v0c    NangateOpenCellLibrary_ff1p25v0c.db     NangateOpenCellLibrary_ff1p25v0c    fast
    ff1p25vn40c  NangateOpenCellLibrary_ff1p25vn40c.db   NangateOpenCellLibrary_ff1p25vn40c  fast
}
file delete -force $rpt_dir
file mkdir $rpt_dir

set in_f  [open $cons_file r]
set out_f [open $clean_sdc w]
while {[gets $in_f line] >= 0} {
    set line [string trimright $line "\r"]
    if {![regexp {^\s*(set_operating_conditions|set_min_library|set_wire_load_mode|set_wire_load_model|set_max_area|set_fix_hold)\b} $line]} {
        puts $out_f $line
    }
}
close $in_f
close $out_f

set link_create_black_boxes false
set summary [open "${rpt_dir}/summary_MET_VIOLATED.rpt" w]
puts $summary "Corner       | OpCond    | Setup Slack         | Hold Slack"
puts $summary "-------------------------------------------------------------------"

foreach {tag db_file lib_name op_cond} $corners {
    puts "\n=== Corner: $tag ($op_cond) ==="
    remove_design -all
    catch {remove_lib -all}

    set search_path [list "." $lib_dir]
    set link_path   [list "*" "${lib_dir}/${db_file}"]

    read_verilog $local_net
    current_design $design
    link_design $design

    set_operating_conditions -library $lib_name $op_cond
    source $clean_sdc
    update_timing

    set setup_rpt "${rpt_dir}/${tag}_setup.rpt"
    set hold_rpt  "${rpt_dir}/${tag}_hold.rpt"

    redirect -file "${rpt_dir}/${tag}_check_timing.rpt" { check_timing -verbose }
    redirect -file $setup_rpt { report_timing -delay_type max -max_paths 10 -slack_lesser_than 10 -significant_digits 4 }
    redirect -file $hold_rpt  { report_timing -delay_type min -max_paths 10 -slack_lesser_than 10 -significant_digits 4 }
    redirect -file "${rpt_dir}/${tag}_violators.rpt"    { report_constraint -all_violators }

    set s_txt [read [set f [open $setup_rpt r]]]; close $f
    set h_txt [read [set f [open $hold_rpt  r]]]; close $f

    set s_out "N/A"
    set h_out "N/A"
    if {[regexp {slack \((MET|VIOLATED)\)\s+([-0-9.]+)} $s_txt -> st val]} { set s_out "$val ($st)" }
    if {[regexp {slack \((MET|VIOLATED)\)\s+([-0-9.]+)} $h_txt -> st val]} { set h_out "$val ($st)" }

    puts $summary [format "%-12s | %-9s | %-19s | %s" $tag $op_cond $s_out $h_out]
}

close $summary
puts "\nSTA finished - summary in ${rpt_dir}/summary_MET_VIOLATED.rpt"