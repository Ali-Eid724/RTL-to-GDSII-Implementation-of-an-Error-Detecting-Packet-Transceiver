module tx_top #(parameter [10:0] HDR_DATA = 11'h7EB) (
    input         clk,
    input         Rst_n,
    input         tx_start,
    output        tx_busy,
    input  [10:0] TX_Data,
    output [14:0] TX_link_out
);

    wire [10:0] payload_reg;
    wire [14:0] hdr_codeword;
    wire [14:0] payload_codeword;

    hamm_encode_11 hamm_unit_Hdr (
        .Data_in   (HDR_DATA),
        .Code_word (hdr_codeword)
    );

    hamm_encode_11 hamm_unit_Pay (
        .Data_in   (payload_reg),
        .Code_word (payload_codeword)
    );

    TX_Fsm #(.HDR_DATA(HDR_DATA)) fsm_unit (
        .clk          (clk),
        .Rst_n        (Rst_n),
        .tx_busy      (tx_busy),
        .tx_start     (tx_start),
        .tx_data      (TX_Data),
        .Hdr_codeword (hdr_codeword),
        .Pay_codeword (payload_codeword),
        .Pay_reg      (payload_reg),
        .tx_link_out  (TX_link_out)
    );

endmodule