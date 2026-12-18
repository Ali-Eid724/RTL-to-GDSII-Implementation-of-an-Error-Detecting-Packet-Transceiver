set design       "transceiver_top"
set base_dir     "/home/ICer/Shared_Folder/Asic_Proooject/Synthesis_v2"
set netlist_file "${base_dir}/output/transceiver_top_S.v"
set cons_file    "${base_dir}/output/transceiver_top.sdc"
set clean_sdc    "${base_dir}/pt_sta/clean_top.sdc"
set rpt_dir      "${base_dir}/pt_sta/reports"
set lib_dir      "/home/ICer/Shared_Folder/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM"

file delete -force $rpt_dir
file mkdir $rpt_dir


if {[file exists $cons_file]} {
    set in_f  [open $cons_file r]
    set out_f [open $clean_sdc w]
    while {[gets $in_f line] >= 0} {
        if {[regexp {^\s*(set_operating_conditions|set_min_library|set_wire_load_mode|set_wire_load_model)\b} $line]} {
            continue
        }
        puts $out_f $line
    }
    close $in_f
    close $out_f
}

# {Corner_Prefix  DB_File  Library_Name  Operating_Condition}
set corners {
    slow     NangateOpenCellLibrary_ss0p95vn40c.db  NangateOpenCellLibrary_ss0p95vn40c  worst_low
    typical  NangateOpenCellLibrary_tt1p1v25c.db    NangateOpenCellLibrary_tt1p1v25c    typical
    fast     NangateOpenCellLibrary_ff1p25v0c.db    NangateOpenCellLibrary_ff1p25v0c    fast
}

set summary [open "${rpt_dir}/summary_MET_VIOLATED.rpt" w]
puts $summary "Corner   | OpCond    | Setup Slack | Hold Slack"
puts $summary "------------------------------------------------"

foreach {tag db_file lib_name op_cond} $corners {
    remove_design -all

    set search_path    [list "." $lib_dir]
    set target_library [list $db_file]
    set link_library   [list "*" $db_file]

    read_verilog $netlist_file
    current_design $design
    link_design

    set_operating_conditions -library $lib_name $op_cond
    if {[file exists $clean_sdc]} {
        source $clean_sdc
    }

    set setup_rpt "${rpt_dir}/${tag}_setup.rpt"
    set hold_rpt  "${rpt_dir}/${tag}_hold.rpt"

    check_timing -verbose > "${rpt_dir}/${tag}_check_timing.rpt"
    report_timing -delay_type max -max_paths 10 -slack_lesser_than 10 > $setup_rpt
    report_timing -delay_type min -max_paths 10 -slack_lesser_than 10 > $hold_rpt

    set f [open $setup_rpt r]; set s_txt [read $f]; close $f
    set f [open $hold_rpt  r]; set h_txt [read $f]; close $f

    set s_out "N/A"
    set h_out "N/A"
    regexp {slack \((MET|VIOLATED)\)\s+([-0-9.]+)} $s_txt -> s_st s_val
    regexp {slack \((MET|VIOLATED)\)\s+([-0-9.]+)} $h_txt -> h_st h_val
    if {[info exists s_st]} { set s_out "${s_val} (${s_st})" }
    if {[info exists h_st]} { set h_out "${h_val} (${h_st})" }

    puts $summary [format "%-8s | %-9s | %-11s | %s" $tag $op_cond $s_out $h_out]
    unset -nocomplain s_st s_val h_st h_val
}

close $summary
exit

