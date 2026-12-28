onerror {quit -code 1}
transcript on

# Use the working directory provided by main.tcl
puts "Working directory: [pwd]"

if {![file exists matlab_vectors.txt]} {
    puts "ERROR: matlab_vectors.txt not found. Run transceiver.m in MATLAB first."
    quit -code 1
}

catch {quit -sim}
catch {vdel -lib work -all}
vlib work
vmap work work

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

vsim -onfinish stop -voptargs=+acc work.tb_transceiver_top
run -all
quit -f
