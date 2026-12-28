module rx_top(
    input [14:0] rx_link_in,
    input clk,
    input rst_n,
    output rx_valid,
    output rx_error,
    output [10:0] rx_data

);
wire parityiscorrect;
wire headeriscorrect;
rx_fsm u1 (.rx_link_in(rx_link_in),.clk(clk),.rst_n(rst_n),.rx_valid(rx_valid),
            .rx_error(rx_error),.parityiscorrect(parityiscorrect),.headeriscorrect(headeriscorrect),.rx_data(rx_data));

paritycheck u2(.data_in(rx_link_in),.parityiscorrect(parityiscorrect));

headerdecoder y3(.data_in(rx_link_in),.headeriscorrect(headeriscorrect),.parityiscorrect(parityiscorrect));



endmodule