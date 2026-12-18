set design "transceiver_top"

set SSLIB "/home/ICer/Shared_Folder/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM/NangateOpenCellLibrary_ss0p95vn40c.db"
set_app_var search_path [list \
    "/home/ICer/Shared_Folder/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM" \
    "/home/ICer/syn_45nm_transceiver/rtl" \
    "/home/ICer/syn_45nm_transceiver/out"]

read_db -technology_library [list $SSLIB]
set_app_var synopsys_auto_setup true

set rtl_files [lsearch -all -inline -not [glob /home/ICer/syn_45nm_transceiver/rtl/*.v] */tb_*.v]
read_verilog -container r -libname WORK -05 $rtl_files
set_top r:/WORK/${design}

read_verilog -container i -libname WORK -05 "/home/ICer/syn_45nm_transceiver/out/${design}_mapped.v"
set_top i:/WORK/${design}

match
set successful [verify]

if {!$successful} {
    diagnose
    analyze_points -failing
}

report_passing_points > "passing_points.rpt"
report_failing_points > "failing_points.rpt"
report_aborted_points > "aborted_points.rpt"
report_unverified_points > "unverified_points.rpt"
report_status > "formality_verification_result.rpt"

start_gui
