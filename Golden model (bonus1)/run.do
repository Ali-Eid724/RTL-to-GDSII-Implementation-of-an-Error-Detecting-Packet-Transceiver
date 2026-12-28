
onerror {quit -code 1}
transcript on

# Move to the folder containing this script.
set script_dir [file dirname [file normalize [info script]]]
cd $script_dir

puts ""
puts "============================================================"
puts " MATLAB / RTL AUTOMATED VERIFICATION"
puts " Working directory: [pwd]"
puts "============================================================"

# matlab files must run first to create results and puts it in the matlab_vectors file
if {![file exists "matlab_vectors.txt"]} {
    puts "ERROR: matlab_vectors.txt was not found."
    puts "Open this folder in MATLAB and run: transceiver"
    quit -code 1
}

# Check that all files exist
set source_files [list \
    Hamming_encode.v \
    tx_fsm.v \
    Tx_wrapper.v \
    rx_fsm.v \
    paritycheck.v \
    headerdecoder.v \
    top.v \
    transceiver_top.v \
    tb_transceiver_top.v \
]

foreach source $source_files {
    if {![file exists $source]} {
        puts "ERROR: Required source file not found: $source"
        quit -code 1
    }
}

# Re-create the work library to avoid stale compiled modules.
if {[file isdirectory "work"]} {
    vdel -lib work -all
}
vlib work
vmap work work

# Compile RTL first, then the MATLAB-vector testbench.
puts ""
puts "--- Compiling RTL and testbench ---"
vlog -work work \
    Hamming_encode.v \
    tx_fsm.v \
    Tx_wrapper.v \
    rx_fsm.v \
    paritycheck.v \
    headerdecoder.v \
    top.v \
    transceiver_top.v \
    tb_transceiver_top.v


puts ""
puts "--- Starting tb_transceiver_top ---"
vsim -onfinish stop -voptargs=+acc work.tb_transceiver_top

# Display the testbench signals in the Wave window.
view wave
add wave -r sim:/tb_transceiver_top/*

# Run until the testbench calls $finish.
puts ""
puts "--- Running all MATLAB-generated test vectors ---"
run -all

puts ""
puts "============================================================"
puts " Simulation finished. Check the Transcript for PASS/FAIL."
puts "============================================================"
