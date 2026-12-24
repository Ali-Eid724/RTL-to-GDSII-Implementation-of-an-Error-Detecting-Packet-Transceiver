transcript on

set script_dir [file dirname [file normalize [info script]]]
cd $script_dir

puts ""
puts "============================================================"
puts " TRANSCEIVER TEST"
puts " Working directory: [pwd]"
puts "============================================================"

set source_files [list \
    ../TX/Hamming_encode.v \
    ../TX/tx_fsm.v \
    ../TX/Tx_wrapper.v \
    ../RX/rx_fsm.v \
    ../RX/paritycheck.v \
    ../RX/headerdecoder.v \
    ../RX/top.v \
    transceiver_top.v \
    tb_transceiver_top.v \
]

foreach source $source_files {
    if {![file exists $source]} {
        puts "ERROR: Required file not found: $source"
        return
    }
}

# Re-create the work library
if {[file isdirectory work]} {
    vdel -lib work -all
}
vlib work
vmap work work

# Compile the RTL
puts ""
puts "--- Compiling RTL and testbench ---"
vlog -work work \
    ../TX/Hamming_encode.v \
    ../TX/tx_fsm.v \
    ../TX/Tx_wrapper.v \
    ../RX/rx_fsm.v \
    ../RX/paritycheck.v \
    ../RX/headerdecoder.v \
    ../RX/top.v \
    transceiver_top.v \
    tb_transceiver_top.v

puts ""
puts "--- Starting tb_transceiver_top ---"
vsim -voptargs=+acc work.tb_transceiver_top

view wave
add wave -r sim:/tb_transceiver_top/*

puts ""
puts "--- Running test cases ---"
run -all

puts ""
puts "============================================================"
puts " TRANSCEIVER TEST FINISHED"
puts " Check the Transcript for PASS/FAIL messages."
puts "============================================================"