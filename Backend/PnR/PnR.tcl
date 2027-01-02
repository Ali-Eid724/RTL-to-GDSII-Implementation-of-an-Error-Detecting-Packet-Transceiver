file delete -force ./report ./output
file mkdir ./report ./output
############### Knobs ####################
set UTIL   0.80   ;
set MARGIN 2.4    ;
set RING_W 0.4    ;
set RING_O 0.8    ;
############### Design Setup ####################
set design transceiver_top
set sc_dir "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
set SS NangateOpenCellLibrary_ss0p95v125c
set FF NangateOpenCellLibrary_ff1p25vn40c
set_app_var search_path    "$sc_dir/lib/Front_End/Liberty/NLDM"
set_app_var target_library "$SS.db"
set_app_var link_library   "* $SS.db $FF.db"
set_min_library $SS.db -min_version $FF.db

file delete -force ./${design}
create_mw_lib ./${design} \
    -technology $sc_dir/tech/techfile/milkyway/FreePDK45_10m.tf \
    -mw_reference_library $sc_dir/lib/Back_End/mdb \
    -open
set_tlu_plus_files \
    -max_tluplus $sc_dir/tech/rcxt/FreePDK45_10m_Cmax.tlup \
    -min_tluplus $sc_dir/tech/rcxt/FreePDK45_10m_Cmin.tlup \
    -tech2itf_map $sc_dir/tech/rcxt/FreePDK45_10m.map

import_designs ../syn/output/${design}.v -format verilog -top ${design} -cel ${design}
set_operating_conditions -min_library $FF -min fast -max_library $SS -max slow
read_sdc ../syn/output/${design}.sdc
save_mw_cel -as ${design}_1_imported
############### FloorPlan ####################
create_floorplan -core_utilization $UTIL \
    -start_first_row -flip_first_row \
    -left_io2core $MARGIN -bottom_io2core $MARGIN \
    -right_io2core $MARGIN -top_io2core $MARGIN
# Tap cells go in before any standard cell placement
add_tap_cell_array -master TAP -distance 20 -pattern normal
save_mw_cel -as ${design}_2_fp
############### Power Network ####################
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
create_rectangular_rings -nets {VDD VSS} \
    -left_offset $RING_O -left_segment_layer metal8 -left_segment_width $RING_W \
    -right_offset $RING_O -right_segment_layer metal8 -right_segment_width $RING_W \
    -bottom_offset $RING_O -bottom_segment_layer metal7 -bottom_segment_width $RING_W \
    -top_offset $RING_O -top_segment_layer metal7 -top_segment_width $RING_W

set core [get_attribute [get_core_area] bbox]
set x0 [lindex $core 0 0]
set x1 [lindex $core 1 0]
foreach part {1 2} {
    set x [format %.1f [expr {$x0 + ($x1 - $x0) * $part / 3.0}]]
    create_power_straps -direction vertical -start_at $x -nets VDD -layer metal6 -width 0.2
    create_power_straps -direction vertical -start_at [expr {$x + 1.0}] -nets VSS -layer metal6 -width 0.2
}

set_preroute_drc_strategy -max_layer metal6
preroute_standard_cells -fill_empty_rows -remove_floating_pieces
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
verify_pg_nets > ./report/pnr_pg_early.rpt
save_mw_cel -as ${design}_3_power
############### Placement ####################
check_physical_design -stage pre_place_opt
check_physical_constraints
place_opt -area_recovery
psynopt -area_recovery
check_legality
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
save_mw_cel -as ${design}_4_placed
############### Metal1 DRC fix ####################
set_ignored_layers -min_routing_layer metal2
set_route_zrt_common_options \
    -global_min_layer_mode allow_pin_connection \
    -connect_within_pins_by_layer_name {{metal1 via_wire_standard_cell_pins}}
############### CTS ####################
set_fix_hold [all_clocks]
set_prefer -min [get_lib_cells "*/BUF_X2 */BUF_X1"]
set_fix_hold_options -preferred_buffer
check_physical_design -stage pre_clock_opt
check_clock_tree
set_driving_cell -lib_cell BUF_X16 -pin Z [get_ports clk]
set_clock_tree_options -clock_trees clk -target_early_delay 0.1 -target_skew 0.1 \
    -max_capacitance 300 -max_fanout 10 -max_transition 0.3
set_clock_tree_options -clock_trees clk -buffer_relocation true -buffer_sizing true \
    -gate_relocation true -gate_sizing true
set_clock_tree_references -references [get_lib_cells */CLKBUF*]
define_routing_rule my_route_rule \
    -widths {metal3 0.14 metal4 0.28 metal5 0.28} \
    -spacings {metal3 0.14 metal4 0.28 metal5 0.28}
set_clock_tree_options -clock_trees clk -routing_rule my_route_rule -layer_list "metal3 metal4 metal5"
set_clock_tree_options -use_default_routing_for_sinks 1
clock_opt -only_cts -no_clock_route
set_propagated_clock [all_clocks]
clock_opt -only_psyn -fix_hold_all_clocks -area_recovery -no_clock_route
route_group -all_clock_nets
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
save_mw_cel -as ${design}_5_cts
############### Routing ####################
check_physical_design -stage pre_route_opt
check_routeability
set_delay_calculation_options -arnoldi_effort low
set_route_options -groute_timing_driven true -groute_incremental true \
    -track_assign_timing_driven true -same_net_notch check_and_fix
set_si_options -route_xtalk_prevention true -delta_delay true -min_delta_delay true \
    -static_noise true -timing_window true
route_opt
psynopt -only_hold_time -congestion
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
save_mw_cel -as ${design}_6_routed
############### Finishing ####################
insert_stdcell_filler \
    -cell_without_metal {FILLCELL_X32 FILLCELL_X16 FILLCELL_X8 FILLCELL_X4 FILLCELL_X2 FILLCELL_X1} \
    -connect_to_power VDD -connect_to_ground VSS
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
route_zrt_eco -open_net_driven true
insert_zrt_redundant_vias
route_zrt_detail -incremental true -initial_drc_from_input true
define_name_rules no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
############### Reports ####################
verify_zrt_route > ./report/pnr_drc.rpt
verify_lvs -check_open_locator -check_short_locator > ./report/pnr_lvs.rpt
verify_pg_nets > ./report/pnr_pg.rpt
check_legality -verbose > ./report/pnr_legality.rpt
check_timing > ./report/pnr_check_timing.rpt
report_timing -delay_type max -max_paths 10 > ./report/pnr_timing_setup.rpt
report_timing -delay_type min -max_paths 10 > ./report/pnr_timing_hold.rpt
report_constraint -all_violators > ./report/pnr_violations.rpt
report_clock_tree -summary > ./report/pnr_clock_tree.rpt
report_clock_timing -type skew > ./report/pnr_skew.rpt
report_qor > ./report/pnr_qor.rpt
report_area > ./report/pnr_area.rpt
report_design_physical -utilization > ./report/pnr_util.rpt
report_power > ./report/pnr_power.rpt
report_design -physical > ./report/pnr_physical.rpt
report_congestion > ./report/pnr_congestion.rpt
save_mw_cel -as ${design}_7_signoff_final
############### Outputs ####################
set_write_stream_options -map_layer $sc_dir/tech/strmout/FreePDK45_10m_gdsout.map \
    -output_filling fill -child_depth 20 -output_outdated_fill -output_pin {text geometry}
write_stream -lib $design -format gds -cells $design ./output/${design}.gds
set verilogout_no_tri true
set verilogout_equation false
write_verilog -pg -no_physical_only_cells ./output/${design}_icc.v
write_verilog -no_physical_only_cells ./output/${design}_icc_nopg.v
extract_rc
write_parasitics -output ./output/${design}.spef
save_mw_cel
close_mw_cel
close_mw_lib
