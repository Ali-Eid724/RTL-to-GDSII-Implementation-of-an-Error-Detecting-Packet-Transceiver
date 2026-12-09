vlib work
vlog headerdecoder.v paritycheck.v rx_fsm.v RX_tb.v top.v
vsim -voptargs=+acc work.RX_tb 
add wave *
run -all