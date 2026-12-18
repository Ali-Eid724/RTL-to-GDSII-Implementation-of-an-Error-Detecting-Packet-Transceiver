# --- 1. run_gls.do ---
set lib_orig  "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
set lib_local "./NangateOpenCellLibrary_local.v"
set netlist   "../syn/output/transceiver_top.v"
set sdf_file  "../syn/output/transceiver_top.sdf"
set tb_file   "./tb_transceiver_top_gls.v"

catch {quit -sim}
if {[file exists $lib_local] == 0} {
    exec cp $lib_orig $lib_local
    exec chmod u+w $lib_local
    exec sed -i {1708s|^|//|} $lib_local
}
if {[file exists work]} { file delete -force work }
vlib work
vmap work work
vlog $lib_local
vlog $netlist
vlog $tb_file
vsim -voptargs=+acc -sdfmax /tb_transceiver_top/dut=$sdf_file work.tb_transceiver_top
add wave /tb_transceiver_top/dut/*
run -all
wave zoom range 1544900ps 1546300ps

# --- 2. measure_delays.do ---
catch {nowhen *}
set t_clk 0
when -label clk_r   {/tb_transceiver_top/dut/clk == 1}            {set t_clk $now}
when -label busy_r  {/tb_transceiver_top/dut/Tx_busy == 1}        {echo "Tx_busy        RISE at $now ps | clk=$t_clk ps | delay=[expr {$now - $t_clk}] ps"}
when -label rxval_r {/tb_transceiver_top/dut/Rx_valid == 1}       {echo "Rx_valid       RISE at $now ps | clk=$t_clk ps | delay=[expr {$now - $t_clk}] ps"}
when -label rxerr_r {/tb_transceiver_top/dut/Rx_error == 1}       {echo "Rx_error       RISE at $now ps | clk=$t_clk ps | delay=[expr {$now - $t_clk}] ps"}
when -label link0_r {/tb_transceiver_top/dut/Tx_link_out[0] == 1} {echo "Tx_link_out\[0\] RISE at $now ps | clk=$t_clk ps | delay=[expr {$now - $t_clk}] ps"}
run -all
quit -f

