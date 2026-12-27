
module TX_Fsm_7eb ( clk, Rst_n, tx_data, Hdr_codeword, Pay_codeword, tx_start, 
        tx_busy, Pay_reg, tx_link_out );
  input [10:0] tx_data;
  input [14:0] Hdr_codeword;
  input [14:0] Pay_codeword;
  output [10:0] Pay_reg;
  output [14:0] tx_link_out;
  input clk, Rst_n, tx_start;
  output tx_busy;
  wire   n42, n78, n65, n68, n86, n88, n16, n17, n18, n19, n20, n21, n22, n23,
         n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n104;

  SNPS_CLOCK_GATE_HIGH_TX_Fsm_7eb_0 clk_gate_Pay_reg_reg_0_ ( .CLK(clk), .EN(
        n86), .ENCLK(n88) );
  DFFR_X1 Pay_reg_reg_10_ ( .D(tx_data[10]), .CK(n88), .RN(Rst_n), .Q(
        Pay_reg[10]) );
  DFFR_X1 Pay_reg_reg_9_ ( .D(tx_data[9]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[9]) );
  DFFR_X1 Pay_reg_reg_8_ ( .D(tx_data[8]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[8]) );
  DFFR_X1 Pay_reg_reg_7_ ( .D(tx_data[7]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[7]) );
  DFFR_X1 Pay_reg_reg_6_ ( .D(tx_data[6]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[6]) );
  DFFR_X1 Pay_reg_reg_5_ ( .D(tx_data[5]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[5]) );
  DFFR_X1 Pay_reg_reg_4_ ( .D(tx_data[4]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[4]) );
  DFFR_X1 Pay_reg_reg_3_ ( .D(tx_data[3]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[3]) );
  DFFR_X1 Pay_reg_reg_2_ ( .D(tx_data[2]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[2]) );
  DFFR_X1 Pay_reg_reg_1_ ( .D(tx_data[1]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[1]) );
  DFFR_X1 Pay_reg_reg_0_ ( .D(tx_data[0]), .CK(n88), .RN(Rst_n), .Q(Pay_reg[0]) );
  DFFR_X1 P_State_reg_0_ ( .D(n78), .CK(clk), .RN(Rst_n), .Q(n16), .QN(n42) );
  DFFR_X1 P_State_reg_1_ ( .D(n104), .CK(clk), .RN(Rst_n), .Q(n65), .QN(n18)
         );
  OR2_X1 U3 ( .A1(n104), .A2(n19), .ZN(tx_busy) );
  NOR2_X2 U4 ( .A1(n18), .A2(n42), .ZN(n19) );
  CLKBUF_X1 U5 ( .A(n68), .Z(n104) );
  NOR2_X1 U6 ( .A1(n42), .A2(n65), .ZN(n68) );
  NAND2_X1 U7 ( .A1(n17), .A2(n35), .ZN(n78) );
  OAI211_X1 U8 ( .C1(n18), .C2(n16), .A(tx_start), .B(Rst_n), .ZN(n35) );
  INV_X1 U9 ( .A(n104), .ZN(n17) );
  INV_X1 U10 ( .A(n20), .ZN(tx_link_out[0]) );
  AOI22_X1 U11 ( .A1(Pay_codeword[0]), .A2(n19), .B1(Hdr_codeword[0]), .B2(
        n104), .ZN(n20) );
  INV_X1 U12 ( .A(n21), .ZN(tx_link_out[1]) );
  AOI22_X1 U13 ( .A1(Pay_codeword[1]), .A2(n19), .B1(Hdr_codeword[1]), .B2(
        n104), .ZN(n21) );
  INV_X1 U14 ( .A(n22), .ZN(tx_link_out[2]) );
  AOI22_X1 U15 ( .A1(Pay_codeword[2]), .A2(n19), .B1(Hdr_codeword[2]), .B2(
        n104), .ZN(n22) );
  INV_X1 U16 ( .A(n23), .ZN(tx_link_out[3]) );
  AOI22_X1 U17 ( .A1(Pay_codeword[3]), .A2(n19), .B1(Hdr_codeword[3]), .B2(
        n104), .ZN(n23) );
  INV_X1 U18 ( .A(n24), .ZN(tx_link_out[4]) );
  AOI22_X1 U19 ( .A1(Pay_codeword[4]), .A2(n19), .B1(Hdr_codeword[4]), .B2(
        n104), .ZN(n24) );
  INV_X1 U20 ( .A(n25), .ZN(tx_link_out[5]) );
  AOI22_X1 U21 ( .A1(Pay_codeword[5]), .A2(n19), .B1(Hdr_codeword[5]), .B2(
        n104), .ZN(n25) );
  INV_X1 U22 ( .A(n26), .ZN(tx_link_out[6]) );
  AOI22_X1 U23 ( .A1(Pay_codeword[6]), .A2(n19), .B1(Hdr_codeword[6]), .B2(
        n104), .ZN(n26) );
  INV_X1 U24 ( .A(n27), .ZN(tx_link_out[7]) );
  AOI22_X1 U25 ( .A1(Pay_codeword[7]), .A2(n19), .B1(Hdr_codeword[7]), .B2(
        n104), .ZN(n27) );
  INV_X1 U26 ( .A(n28), .ZN(tx_link_out[8]) );
  AOI22_X1 U27 ( .A1(Pay_codeword[8]), .A2(n19), .B1(Hdr_codeword[8]), .B2(
        n104), .ZN(n28) );
  INV_X1 U28 ( .A(n29), .ZN(tx_link_out[9]) );
  AOI22_X1 U29 ( .A1(Pay_codeword[9]), .A2(n19), .B1(Hdr_codeword[9]), .B2(
        n104), .ZN(n29) );
  INV_X1 U30 ( .A(n30), .ZN(tx_link_out[10]) );
  AOI22_X1 U31 ( .A1(Pay_codeword[10]), .A2(n19), .B1(Hdr_codeword[10]), .B2(
        n104), .ZN(n30) );
  INV_X1 U32 ( .A(n31), .ZN(tx_link_out[11]) );
  AOI22_X1 U33 ( .A1(Pay_codeword[11]), .A2(n19), .B1(Hdr_codeword[11]), .B2(
        n104), .ZN(n31) );
  INV_X1 U34 ( .A(n32), .ZN(tx_link_out[12]) );
  AOI22_X1 U35 ( .A1(Pay_codeword[12]), .A2(n19), .B1(Hdr_codeword[12]), .B2(
        n104), .ZN(n32) );
  INV_X1 U36 ( .A(n33), .ZN(tx_link_out[13]) );
  AOI22_X1 U37 ( .A1(Pay_codeword[13]), .A2(n19), .B1(Hdr_codeword[13]), .B2(
        n104), .ZN(n33) );
  INV_X1 U38 ( .A(n34), .ZN(tx_link_out[14]) );
  AOI22_X1 U39 ( .A1(Pay_codeword[14]), .A2(n19), .B1(Hdr_codeword[14]), .B2(
        n104), .ZN(n34) );
  AND3_X1 U40 ( .A1(tx_start), .A2(n18), .A3(n42), .ZN(n86) );
endmodule


module tx_top_7eb ( clk, Rst_n, tx_start, tx_busy, TX_Data, TX_link_out );
  input [10:0] TX_Data;
  output [14:0] TX_link_out;
  input clk, Rst_n, tx_start;
  output tx_busy;

  wire   [14:0] hdr_codeword;
  wire   [10:0] payload_reg;
  wire   [14:0] payload_codeword;

  hamm_encode_11_0 hamm_unit_Hdr ( .Data_in({1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 
        1'b1, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1}), .Code_word(hdr_codeword) );
  hamm_encode_11_1 hamm_unit_Pay ( .Data_in(payload_reg), .Code_word(
        payload_codeword) );
  TX_Fsm_7eb fsm_unit ( .clk(clk), .Rst_n(Rst_n), .tx_data(TX_Data), 
        .Hdr_codeword(hdr_codeword), .Pay_codeword(payload_codeword), 
        .tx_start(tx_start), .tx_busy(tx_busy), .Pay_reg(payload_reg), 
        .tx_link_out(TX_link_out) );
endmodule


module rx_fsm ( rx_link_in, clk, rst_n, rx_valid, rx_error, parityiscorrect, 
        headeriscorrect, rx_data );
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n, parityiscorrect, headeriscorrect;
  output rx_valid, rx_error;
  wire   n92, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15,
         n16, n17, n18, n19, n20, n21, n22;

  NAND3_X1 U36 ( .A1(n14), .A2(n2), .A3(n18), .ZN(n17) );
  NAND4_X1 U37 ( .A1(n19), .A2(n20), .A3(n21), .A4(n22), .ZN(n18) );
  DFFR_X1 cs_reg ( .D(n1), .CK(clk), .RN(rst_n), .Q(n92), .QN(n2) );
  NAND2_X1 U3 ( .A1(parityiscorrect), .A2(n92), .ZN(n16) );
  NOR2_X1 U4 ( .A1(n16), .A2(n13), .ZN(rx_data[0]) );
  INV_X1 U5 ( .A(rx_link_in[4]), .ZN(n13) );
  NOR2_X1 U6 ( .A1(n16), .A2(n12), .ZN(rx_data[1]) );
  INV_X1 U7 ( .A(rx_link_in[5]), .ZN(n12) );
  NOR2_X1 U8 ( .A1(n16), .A2(n11), .ZN(rx_data[2]) );
  INV_X1 U9 ( .A(rx_link_in[6]), .ZN(n11) );
  NOR2_X1 U10 ( .A1(n16), .A2(n10), .ZN(rx_data[3]) );
  INV_X1 U11 ( .A(rx_link_in[7]), .ZN(n10) );
  NOR2_X1 U12 ( .A1(n16), .A2(n9), .ZN(rx_data[4]) );
  INV_X1 U13 ( .A(rx_link_in[8]), .ZN(n9) );
  NOR2_X1 U14 ( .A1(n16), .A2(n8), .ZN(rx_data[5]) );
  INV_X1 U15 ( .A(rx_link_in[9]), .ZN(n8) );
  NOR2_X1 U16 ( .A1(n16), .A2(n7), .ZN(rx_data[6]) );
  INV_X1 U17 ( .A(rx_link_in[10]), .ZN(n7) );
  NOR2_X1 U18 ( .A1(n16), .A2(n6), .ZN(rx_data[7]) );
  INV_X1 U19 ( .A(rx_link_in[11]), .ZN(n6) );
  NOR2_X1 U20 ( .A1(n16), .A2(n5), .ZN(rx_data[8]) );
  INV_X1 U21 ( .A(rx_link_in[12]), .ZN(n5) );
  NOR2_X1 U22 ( .A1(n16), .A2(n4), .ZN(rx_data[9]) );
  INV_X1 U23 ( .A(rx_link_in[13]), .ZN(n4) );
  NOR2_X1 U24 ( .A1(n16), .A2(n3), .ZN(rx_data[10]) );
  INV_X1 U25 ( .A(rx_link_in[14]), .ZN(n3) );
  NOR4_X1 U26 ( .A1(rx_link_in[5]), .A2(rx_link_in[4]), .A3(rx_link_in[3]), 
        .A4(rx_link_in[2]), .ZN(n21) );
  NOR4_X1 U27 ( .A1(rx_link_in[9]), .A2(rx_link_in[8]), .A3(rx_link_in[7]), 
        .A4(rx_link_in[6]), .ZN(n22) );
  NOR4_X1 U28 ( .A1(rx_link_in[1]), .A2(rx_link_in[14]), .A3(rx_link_in[13]), 
        .A4(rx_link_in[12]), .ZN(n20) );
  NOR3_X1 U29 ( .A1(rx_link_in[0]), .A2(rx_link_in[11]), .A3(rx_link_in[10]), 
        .ZN(n19) );
  INV_X1 U30 ( .A(n15), .ZN(n1) );
  NAND2_X1 U31 ( .A1(n15), .A2(n16), .ZN(rx_valid) );
  OAI21_X1 U32 ( .B1(parityiscorrect), .B2(n2), .A(n17), .ZN(rx_error) );
  NAND2_X1 U33 ( .A1(headeriscorrect), .A2(n2), .ZN(n15) );
  INV_X1 U34 ( .A(headeriscorrect), .ZN(n14) );
endmodule


module paritycheck ( data_in, parityiscorrect );
  input [14:0] data_in;
  output parityiscorrect;
  wire   n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16, n17, n18, n19,
         n20, n21, n22, n678, n679, n680, n681;

  XOR2_X1 U7 ( .A(n7), .B(n8), .Z(n6) );
  XOR2_X1 U8 ( .A(data_in[8]), .B(data_in[3]), .Z(n10) );
  XOR2_X1 U10 ( .A(n13), .B(n14), .Z(n12) );
  XOR2_X1 U11 ( .A(data_in[10]), .B(n15), .Z(n11) );
  XOR2_X1 U12 ( .A(data_in[5]), .B(data_in[1]), .Z(n15) );
  XOR2_X1 U14 ( .A(n14), .B(n8), .Z(n17) );
  XOR2_X1 U15 ( .A(data_in[6]), .B(data_in[14]), .Z(n8) );
  XOR2_X1 U16 ( .A(data_in[8]), .B(data_in[13]), .Z(n14) );
  XOR2_X1 U17 ( .A(n18), .B(n19), .Z(n16) );
  XOR2_X1 U18 ( .A(data_in[7]), .B(data_in[2]), .Z(n19) );
  XOR2_X1 U20 ( .A(n13), .B(n18), .Z(n21) );
  XOR2_X1 U21 ( .A(data_in[11]), .B(data_in[9]), .Z(n18) );
  XOR2_X1 U22 ( .A(data_in[0]), .B(n9), .Z(n20) );
  XOR2_X1 U1 ( .A(data_in[5]), .B(data_in[4]), .Z(n9) );
  XNOR2_X1 U2 ( .A(n22), .B(data_in[12]), .ZN(n13) );
  XNOR2_X1 U3 ( .A(data_in[6]), .B(data_in[7]), .ZN(n22) );
  XNOR2_X1 U4 ( .A(data_in[11]), .B(n10), .ZN(n5) );
  AND4_X1 U5 ( .A1(n678), .A2(n679), .A3(n680), .A4(n681), .ZN(parityiscorrect) );
  XNOR2_X1 U6 ( .A(n20), .B(n21), .ZN(n678) );
  XNOR2_X1 U9 ( .A(n16), .B(n17), .ZN(n679) );
  XNOR2_X1 U13 ( .A(n11), .B(n12), .ZN(n680) );
  XNOR2_X1 U19 ( .A(n5), .B(n6), .ZN(n681) );
  XNOR2_X1 U23 ( .A(data_in[10]), .B(n9), .ZN(n7) );
endmodule


module headerdecoder ( data_in, headeriscorrect, parityiscorrect );
  input [14:0] data_in;
  input parityiscorrect;
  output headeriscorrect;
  wire   n5, n106, n107, n108, n109;

  NOR2_X1 U1 ( .A1(data_in[8]), .A2(data_in[6]), .ZN(n5) );
  AND4_X1 U2 ( .A1(n106), .A2(n107), .A3(n108), .A4(n109), .ZN(headeriscorrect) );
  AND2_X1 U3 ( .A1(n5), .A2(data_in[10]), .ZN(n106) );
  AND3_X1 U4 ( .A1(data_in[12]), .A2(data_in[11]), .A3(data_in[13]), .ZN(n107)
         );
  AND3_X1 U5 ( .A1(data_in[4]), .A2(data_in[14]), .A3(data_in[5]), .ZN(n108)
         );
  AND3_X1 U6 ( .A1(data_in[9]), .A2(data_in[7]), .A3(parityiscorrect), .ZN(
        n109) );
endmodule


module rx_top ( rx_link_in, clk, rst_n, rx_valid, rx_error, rx_data );
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n;
  output rx_valid, rx_error;
  wire   parityiscorrect, headeriscorrect;

  rx_fsm u1 ( .rx_link_in(rx_link_in), .clk(clk), .rst_n(rst_n), .rx_valid(
        rx_valid), .rx_error(rx_error), .parityiscorrect(parityiscorrect), 
        .headeriscorrect(headeriscorrect), .rx_data(rx_data) );
  paritycheck u2 ( .data_in(rx_link_in), .parityiscorrect(parityiscorrect) );
  headerdecoder y3 ( .data_in(rx_link_in), .headeriscorrect(headeriscorrect), 
        .parityiscorrect(parityiscorrect) );
endmodule


module transceiver_top ( clk, rst_n, Tx_start, Tx_data, Tx_busy, Tx_link_out, 
        Rx_link_in, Rx_data, Rx_valid, Rx_error );
  input [10:0] Tx_data;
  output [14:0] Tx_link_out;
  input [14:0] Rx_link_in;
  output [10:0] Rx_data;
  input clk, rst_n, Tx_start;
  output Tx_busy, Rx_valid, Rx_error;


  tx_top_7eb u_tx ( .clk(clk), .Rst_n(rst_n), .tx_start(Tx_start), .tx_busy(
        Tx_busy), .TX_Data(Tx_data), .TX_link_out(Tx_link_out) );
  rx_top u_rx ( .rx_link_in(Rx_link_in), .clk(clk), .rst_n(rst_n), .rx_valid(
        Rx_valid), .rx_error(Rx_error), .rx_data(Rx_data) );
endmodule

