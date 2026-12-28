set _script_dir [file dirname [file normalize [info script]]]
cd $_script_dir

set design transceiver_top
set sc_dir "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
if {[info exists ::env(SC_LIB_ROOT)] && $::env(SC_LIB_ROOT) ne ""} {
    set sc_dir [file normalize $::env(SC_LIB_ROOT)]
}
set lib_dir [file join $sc_dir lib Front_End Liberty NLDM]

remove_design -all

set_app_var search_path ". $lib_dir"
set_app_var link_library "* NangateOpenCellLibrary_ss0p95v125c.db"
set_app_var target_library "NangateOpenCellLibrary_ss0p95v125c.db"

sh rm -rf work report output
sh mkdir -p work report output
define_design_lib work -path ./work

# --- TX Submodules ---
analyze -library work -format verilog ../RTL/TX/Hamming_encode.v
analyze -library work -format verilog ../RTL/TX/tx_fsm.v
analyze -library work -format verilog ../RTL/TX/Tx_wrapper.v

# --- RX Submodules ---
analyze -library work -format verilog ../RTL/RX/headerdecoder.v
analyze -library work -format verilog ../RTL/RX/paritycheck.v
analyze -library work -format verilog ../RTL/RX/rx_fsm.v
analyze -library work -format verilog ../RTL/RX/top.v

# --- System Top Level ---
analyze -library work -format verilog ../RTL/system/transceiver_top.v

elaborate $design -lib work
current_design $design
if {![link]} { error "LINK FAILED after elaborate " }
uniquify
if {![link]} { error "LINK FAILED " }
check_design

set clk_period 3.4
set half_period [expr {$clk_period / 2.0}]
set io_delay [expr {$clk_period * 0.2}]

create_clock -name clk -period $clk_period -waveform [list 0 $half_period] [get_ports clk]
set_input_delay -max $io_delay -clock [get_clocks clk] [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay -max $io_delay -clock [get_clocks clk] [all_outputs]
set_clock_uncertainty -setup 0.35 [get_clocks clk]
set_clock_uncertainty -hold 0.05 [get_clocks clk]
set_fix_hold [all_clocks]

set_max_area 0
report_clock
check_timing

report_lib NangateOpenCellLibrary_ss0p95v125c
report_design

compile -map_effort medium
if {![link]} { error "LINK FAILED after compile " }

report_area > ./report/synth_area.rpt
report_cell > ./report/synth_cells.rpt
report_qor > ./report/synth_qor.rpt
report_resources > ./report/synth_resources.rpt
report_timing -max_paths 10 > ./report/synth_timing.rpt
report_timing -delay_type min > ./report/synth_timing_hold.rpt
report_power > ./report/synth_power.rpt

define_name_rules no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy

if {![link]} { error "LINK FAILED after change_names " }
puts "Designs in memory before write: [list_designs]"

set verilogout_no_tri true
set verilogout_equation false

write_sdc output/${design}.sdc
write -hierarchy -format verilog -output output/${design}.v
write -f ddc -hierarchy -output output/${design}.ddc
write_sdf output/${design}.sdf