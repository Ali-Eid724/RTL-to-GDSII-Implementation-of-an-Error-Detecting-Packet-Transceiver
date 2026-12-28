
module transceiver_top #(parameter [10:0] HDR_DATA = 11'h7EB) (
    input         clk,
    input         rst_n,

    // Transmit side
    input         Tx_start,
    input  [10:0] Tx_data,
    output        Tx_busy,
    output [14:0] Tx_link_out,

    // Receive side
    input  [14:0] Rx_link_in,
    output [10:0] Rx_data,
    output        Rx_valid,
    output        Rx_error
);

    tx_top #(.HDR_DATA(HDR_DATA)) u_tx (
        .clk         (clk),
        .Rst_n       (rst_n),
        .tx_start    (Tx_start),
        .tx_busy     (Tx_busy),
        .TX_Data     (Tx_data),
        .TX_link_out (Tx_link_out)
    );

    rx_top u_rx (
        .rx_link_in (Rx_link_in),
        .clk        (clk),
        .rst_n      (rst_n),
        .rx_valid   (Rx_valid),
        .rx_error   (Rx_error),
        .rx_data    (Rx_data)
    );

endmodule
