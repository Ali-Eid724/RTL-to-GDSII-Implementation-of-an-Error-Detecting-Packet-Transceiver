
onerror {quit -code 1}
transcript on

set script_dir [file dirname [file normalize [info script]]]
cd $script_dir
set project_root [file normalize [file join $script_dir ..]]

set sc_dir "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
if {[info exists ::env(SC_LIB_ROOT)] && $::env(SC_LIB_ROOT) ne ""} {
    set sc_dir [file normalize $::env(SC_LIB_ROOT)]
}
set lib_orig [file join $sc_dir lib Front_End Verilog NangateOpenCellLibrary.v]
set lib_local [file join $script_dir NangateOpenCellLibrary_local.v]
set netlist [file join $project_root synthesis output transceiver_top.v]
set sdf_file [file join $project_root synthesis output transceiver_top.sdf]
set tb_file [file join $project_root RTL system tb_transceiver_top.v]

foreach required [list $lib_orig $netlist $sdf_file $tb_file] {
    if {![file exists $required]} {
        puts "ERROR: Required gate-level simulation file not found: $required"
        quit -code 1
    }
}

catch {quit -sim}
catch {vdel -lib work -all}
if {[file exists $lib_local]} { file delete -force $lib_local }
file copy -force $lib_orig $lib_local
catch {exec chmod u+w $lib_local}
# Retain the small compatibility edit present in the original project flow.
catch {exec sed -i {1708s|^|//|} $lib_local}

vlib work
vmap work work
vlog -work work $lib_local
vlog -work work $netlist
vlog -work work $tb_file

vsim -onfinish stop -voptargs=+acc -sdfmax /tb_transceiver_top/dut=$sdf_file work.tb_transceiver_top
add wave -r /tb_transceiver_top/dut/*
run -all

puts "Gate-level simulation completed. Check the transcript for test results."
quit -f
