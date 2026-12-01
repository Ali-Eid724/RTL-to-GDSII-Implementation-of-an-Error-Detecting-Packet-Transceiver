# Quit any active simulation
quit -sim

# Clean and recreate work library
if {[file exists work]} {
    vdel -all -lib work
}
vlib work
vmap work work

# Compile RTL and testbench files
vlog -work work Hamming_encode.v
vlog -work work tx_fsm.v
vlog -work work Tx_wrapper.v
vlog -sv -work work tb_tx_top.v

# Start simulation on top-level testbench
vsim -voptargs="+acc" work.tb_tx_top

# Add signals to waveform viewer
add wave -divider "Clock & Reset"
add wave /tb_tx_top/clk
add wave /tb_tx_top/rst_n

add wave -divider "TX Inputs & Status"
add wave /tb_tx_top/Tx_start
add wave -radix hex /tb_tx_top/Tx_data
add wave /tb_tx_top/Tx_busy

add wave -divider "TX Link Output"
add wave -radix hex /tb_tx_top/Tx_link_out

add wave -divider "Internal FSM & Payload"
add wave /tb_tx_top/dut/fsm_unit/P_State
add wave /tb_tx_top/dut/fsm_unit/N_State
add wave -radix hex /tb_tx_top/dut/fsm_unit/Pay_reg
add wave -radix hex /tb_tx_top/dut/hdr_codeword
add wave -radix hex /tb_tx_top/dut/payload_codeword

# Run simulation until $finish
run -all