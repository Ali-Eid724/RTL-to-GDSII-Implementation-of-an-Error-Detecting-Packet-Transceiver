
module TX_Fsm_7eb ( clk, Rst_n, tx_data, Hdr_codeword, Pay_codeword, tx_start, 
        tx_busy, Pay_reg, tx_link_out );
  input [10:0] tx_data;
  input [14:0] Hdr_codeword;
  input [14:0] Pay_codeword;
  output [10:0] Pay_reg;
  output [14:0] tx_link_out;
  input clk, Rst_n, tx_start;
  output tx_busy;
  wire   n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45,
         n46, n47, n48, n49, n50, n51, n52, n53, n54, n55, n74, n73, n16, n17,
         n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31,
         n56, n57, n58, n59, n60, n61, n62, n63, n64, n65, n66, n67, n68, n69,
         n70, n71, n72;

  DFFR_X1 Pay_reg_reg_10_ ( .D(n54), .CK(clk), .RN(Rst_n), .Q(Pay_reg[10]), 
        .QN(n43) );
  DFFR_X1 Pay_reg_reg_9_ ( .D(n53), .CK(clk), .RN(Rst_n), .Q(Pay_reg[9]), .QN(
        n41) );
  DFFR_X1 Pay_reg_reg_8_ ( .D(n52), .CK(clk), .RN(Rst_n), .Q(Pay_reg[8]), .QN(
        n40) );
  DFFR_X1 Pay_reg_reg_7_ ( .D(n51), .CK(clk), .RN(Rst_n), .Q(Pay_reg[7]), .QN(
        n39) );
  DFFR_X1 Pay_reg_reg_6_ ( .D(n50), .CK(clk), .RN(Rst_n), .Q(Pay_reg[6]), .QN(
        n38) );
  DFFR_X1 Pay_reg_reg_5_ ( .D(n49), .CK(clk), .RN(Rst_n), .Q(Pay_reg[5]), .QN(
        n37) );
  DFFR_X1 Pay_reg_reg_4_ ( .D(n48), .CK(clk), .RN(Rst_n), .Q(Pay_reg[4]), .QN(
        n36) );
  DFFR_X1 Pay_reg_reg_3_ ( .D(n47), .CK(clk), .RN(Rst_n), .Q(Pay_reg[3]), .QN(
        n35) );
  DFFR_X1 Pay_reg_reg_2_ ( .D(n46), .CK(clk), .RN(Rst_n), .Q(Pay_reg[2]), .QN(
        n34) );
  DFFR_X1 Pay_reg_reg_1_ ( .D(n45), .CK(clk), .RN(Rst_n), .Q(Pay_reg[1]), .QN(
        n33) );
  DFFR_X1 Pay_reg_reg_0_ ( .D(n44), .CK(clk), .RN(Rst_n), .Q(Pay_reg[0]), .QN(
        n32) );
  DFFR_X1 P_State_reg_1_ ( .D(n74), .CK(clk), .RN(Rst_n), .Q(n73), .QN(n18) );
  DFFR_X1 P_State_reg_0_ ( .D(n55), .CK(clk), .RN(Rst_n), .Q(n19), .QN(n42) );
  INV_X1 U3 ( .A(n72), .ZN(n17) );
  OR2_X1 U4 ( .A1(n74), .A2(n31), .ZN(tx_busy) );
  NOR2_X2 U5 ( .A1(n42), .A2(n73), .ZN(n74) );
  NAND3_X1 U6 ( .A1(n42), .A2(n18), .A3(tx_start), .ZN(n72) );
  NOR2_X2 U7 ( .A1(n18), .A2(n42), .ZN(n31) );
  OAI22_X1 U8 ( .A1(n32), .A2(n17), .B1(n72), .B2(n30), .ZN(n44) );
  INV_X1 U9 ( .A(tx_data[0]), .ZN(n30) );
  OAI22_X1 U10 ( .A1(n33), .A2(n17), .B1(n72), .B2(n29), .ZN(n45) );
  INV_X1 U11 ( .A(tx_data[1]), .ZN(n29) );
  OAI22_X1 U12 ( .A1(n34), .A2(n17), .B1(n72), .B2(n28), .ZN(n46) );
  INV_X1 U13 ( .A(tx_data[2]), .ZN(n28) );
  OAI22_X1 U14 ( .A1(n35), .A2(n17), .B1(n72), .B2(n27), .ZN(n47) );
  INV_X1 U15 ( .A(tx_data[3]), .ZN(n27) );
  OAI22_X1 U16 ( .A1(n36), .A2(n17), .B1(n72), .B2(n26), .ZN(n48) );
  INV_X1 U17 ( .A(tx_data[4]), .ZN(n26) );
  OAI22_X1 U18 ( .A1(n37), .A2(n17), .B1(n72), .B2(n25), .ZN(n49) );
  INV_X1 U19 ( .A(tx_data[5]), .ZN(n25) );
  OAI22_X1 U20 ( .A1(n38), .A2(n17), .B1(n72), .B2(n24), .ZN(n50) );
  INV_X1 U21 ( .A(tx_data[6]), .ZN(n24) );
  OAI22_X1 U22 ( .A1(n39), .A2(n17), .B1(n72), .B2(n23), .ZN(n51) );
  INV_X1 U23 ( .A(tx_data[7]), .ZN(n23) );
  OAI22_X1 U24 ( .A1(n40), .A2(n17), .B1(n72), .B2(n22), .ZN(n52) );
  INV_X1 U25 ( .A(tx_data[8]), .ZN(n22) );
  OAI22_X1 U26 ( .A1(n41), .A2(n17), .B1(n72), .B2(n21), .ZN(n53) );
  INV_X1 U27 ( .A(tx_data[9]), .ZN(n21) );
  OAI22_X1 U28 ( .A1(n43), .A2(n17), .B1(n72), .B2(n20), .ZN(n54) );
  INV_X1 U29 ( .A(tx_data[10]), .ZN(n20) );
  INV_X1 U30 ( .A(n56), .ZN(tx_link_out[0]) );
  AOI22_X1 U31 ( .A1(Pay_codeword[0]), .A2(n31), .B1(Hdr_codeword[0]), .B2(n74), .ZN(n56) );
  INV_X1 U32 ( .A(n57), .ZN(tx_link_out[1]) );
  AOI22_X1 U33 ( .A1(Pay_codeword[1]), .A2(n31), .B1(Hdr_codeword[1]), .B2(n74), .ZN(n57) );
  INV_X1 U34 ( .A(n58), .ZN(tx_link_out[2]) );
  AOI22_X1 U35 ( .A1(Pay_codeword[2]), .A2(n31), .B1(Hdr_codeword[2]), .B2(n74), .ZN(n58) );
  INV_X1 U36 ( .A(n59), .ZN(tx_link_out[3]) );
  AOI22_X1 U37 ( .A1(Pay_codeword[3]), .A2(n31), .B1(Hdr_codeword[3]), .B2(n74), .ZN(n59) );
  INV_X1 U38 ( .A(n60), .ZN(tx_link_out[4]) );
  AOI22_X1 U39 ( .A1(Pay_codeword[4]), .A2(n31), .B1(Hdr_codeword[4]), .B2(n74), .ZN(n60) );
  INV_X1 U40 ( .A(n61), .ZN(tx_link_out[5]) );
  AOI22_X1 U41 ( .A1(Pay_codeword[5]), .A2(n31), .B1(Hdr_codeword[5]), .B2(n74), .ZN(n61) );
  INV_X1 U42 ( .A(n62), .ZN(tx_link_out[6]) );
  AOI22_X1 U43 ( .A1(Pay_codeword[6]), .A2(n31), .B1(Hdr_codeword[6]), .B2(n74), .ZN(n62) );
  INV_X1 U44 ( .A(n63), .ZN(tx_link_out[7]) );
  AOI22_X1 U45 ( .A1(Pay_codeword[7]), .A2(n31), .B1(Hdr_codeword[7]), .B2(n74), .ZN(n63) );
  INV_X1 U46 ( .A(n64), .ZN(tx_link_out[8]) );
  AOI22_X1 U47 ( .A1(Pay_codeword[8]), .A2(n31), .B1(Hdr_codeword[8]), .B2(n74), .ZN(n64) );
  INV_X1 U48 ( .A(n65), .ZN(tx_link_out[9]) );
  AOI22_X1 U49 ( .A1(Pay_codeword[9]), .A2(n31), .B1(Hdr_codeword[9]), .B2(n74), .ZN(n65) );
  INV_X1 U50 ( .A(n66), .ZN(tx_link_out[10]) );
  AOI22_X1 U51 ( .A1(Pay_codeword[10]), .A2(n31), .B1(Hdr_codeword[10]), .B2(
        n74), .ZN(n66) );
  INV_X1 U52 ( .A(n67), .ZN(tx_link_out[11]) );
  AOI22_X1 U53 ( .A1(Pay_codeword[11]), .A2(n31), .B1(Hdr_codeword[11]), .B2(
        n74), .ZN(n67) );
  INV_X1 U54 ( .A(n68), .ZN(tx_link_out[12]) );
  AOI22_X1 U55 ( .A1(Pay_codeword[12]), .A2(n31), .B1(Hdr_codeword[12]), .B2(
        n74), .ZN(n68) );
  INV_X1 U56 ( .A(n69), .ZN(tx_link_out[13]) );
  AOI22_X1 U57 ( .A1(Pay_codeword[13]), .A2(n31), .B1(Hdr_codeword[13]), .B2(
        n74), .ZN(n69) );
  INV_X1 U58 ( .A(n70), .ZN(tx_link_out[14]) );
  AOI22_X1 U59 ( .A1(Pay_codeword[14]), .A2(n31), .B1(Hdr_codeword[14]), .B2(
        n74), .ZN(n70) );
  NAND2_X1 U60 ( .A1(n16), .A2(n71), .ZN(n55) );
  INV_X1 U61 ( .A(n74), .ZN(n16) );
  OAI211_X1 U62 ( .C1(n18), .C2(n19), .A(Rst_n), .B(tx_start), .ZN(n71) );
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
  wire   n2, n1, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n16, n17,
         n18, n20, n21, n22, n23, n15;

  DFFR_X1 cs_reg ( .D(n3), .CK(clk), .RN(rst_n), .Q(n1), .QN(n2) );
  NAND2_X2 U22 ( .A1(parityiscorrect), .A2(n1), .ZN(n17) );
  NOR2_X1 U3 ( .A1(n17), .A2(n12), .ZN(rx_data[2]) );
  NOR2_X1 U4 ( .A1(n17), .A2(n13), .ZN(rx_data[1]) );
  INV_X1 U5 ( .A(rx_link_in[5]), .ZN(n13) );
  NAND2_X1 U6 ( .A1(n16), .A2(n17), .ZN(rx_valid) );
  INV_X1 U7 ( .A(n16), .ZN(n3) );
  NOR4_X1 U8 ( .A1(rx_link_in[5]), .A2(rx_link_in[4]), .A3(rx_link_in[3]), 
        .A4(rx_link_in[2]), .ZN(n22) );
  NOR4_X1 U9 ( .A1(rx_link_in[1]), .A2(rx_link_in[14]), .A3(rx_link_in[13]), 
        .A4(rx_link_in[12]), .ZN(n21) );
  NOR2_X1 U10 ( .A1(n17), .A2(n11), .ZN(rx_data[3]) );
  INV_X1 U11 ( .A(rx_link_in[7]), .ZN(n11) );
  NOR2_X1 U12 ( .A1(n17), .A2(n10), .ZN(rx_data[4]) );
  INV_X1 U13 ( .A(rx_link_in[8]), .ZN(n10) );
  NOR2_X1 U14 ( .A1(n17), .A2(n9), .ZN(rx_data[5]) );
  INV_X1 U15 ( .A(rx_link_in[9]), .ZN(n9) );
  NOR2_X1 U16 ( .A1(n17), .A2(n8), .ZN(rx_data[6]) );
  INV_X1 U17 ( .A(rx_link_in[10]), .ZN(n8) );
  NOR2_X1 U18 ( .A1(n17), .A2(n7), .ZN(rx_data[7]) );
  NOR2_X1 U19 ( .A1(n17), .A2(n6), .ZN(rx_data[8]) );
  INV_X1 U20 ( .A(rx_link_in[12]), .ZN(n6) );
  NOR2_X1 U21 ( .A1(n17), .A2(n5), .ZN(rx_data[9]) );
  INV_X1 U23 ( .A(rx_link_in[13]), .ZN(n5) );
  NOR2_X1 U24 ( .A1(n17), .A2(n4), .ZN(rx_data[10]) );
  INV_X1 U25 ( .A(rx_link_in[14]), .ZN(n4) );
  NOR2_X1 U26 ( .A1(n17), .A2(n14), .ZN(rx_data[0]) );
  INV_X1 U27 ( .A(rx_link_in[4]), .ZN(n14) );
  OR3_X1 U28 ( .A1(n15), .A2(headeriscorrect), .A3(n1), .ZN(n18) );
  AND4_X1 U29 ( .A1(n20), .A2(n21), .A3(n22), .A4(n23), .ZN(n15) );
  INV_X1 U30 ( .A(rx_link_in[11]), .ZN(n7) );
  NOR3_X1 U31 ( .A1(rx_link_in[0]), .A2(rx_link_in[11]), .A3(rx_link_in[10]), 
        .ZN(n20) );
  INV_X1 U32 ( .A(rx_link_in[6]), .ZN(n12) );
  NOR4_X1 U33 ( .A1(rx_link_in[9]), .A2(rx_link_in[8]), .A3(rx_link_in[7]), 
        .A4(rx_link_in[6]), .ZN(n23) );
  OAI21_X1 U34 ( .B1(parityiscorrect), .B2(n2), .A(n18), .ZN(rx_error) );
  NAND2_X1 U35 ( .A1(n2), .A2(headeriscorrect), .ZN(n16) );
endmodule


module paritycheck ( data_in, parityiscorrect );
  input [14:0] data_in;
  output parityiscorrect;
  wire   n5, n6, n8, n10, n13, n14, n15, n16, n17, n18, n19, n20, n21, n7, n9,
         n11, n12, n22, n23, n24, n25, n26, n27;

  XOR2_X1 U8 ( .A(data_in[7]), .B(data_in[1]), .Z(n10) );
  XOR2_X1 U11 ( .A(data_in[8]), .B(data_in[10]), .Z(n8) );
  XOR2_X1 U14 ( .A(n16), .B(n17), .Z(n15) );
  XOR2_X1 U15 ( .A(data_in[13]), .B(data_in[11]), .Z(n17) );
  XOR2_X1 U16 ( .A(n18), .B(n19), .Z(n14) );
  XOR2_X1 U17 ( .A(data_in[2]), .B(data_in[14]), .Z(n19) );
  XOR2_X1 U18 ( .A(data_in[8]), .B(data_in[6]), .Z(n18) );
  XOR2_X1 U20 ( .A(n13), .B(n16), .Z(n21) );
  XOR2_X1 U21 ( .A(data_in[7]), .B(data_in[9]), .Z(n16) );
  XOR2_X1 U23 ( .A(data_in[12]), .B(data_in[0]), .Z(n20) );
  AND4_X1 U1 ( .A1(n24), .A2(n25), .A3(n26), .A4(n27), .ZN(parityiscorrect) );
  XNOR2_X1 U2 ( .A(n7), .B(n8), .ZN(n6) );
  XOR2_X1 U3 ( .A(data_in[12]), .B(n23), .Z(n7) );
  XNOR2_X1 U4 ( .A(n9), .B(n11), .ZN(n26) );
  XNOR2_X1 U5 ( .A(n13), .B(n8), .ZN(n9) );
  XNOR2_X1 U6 ( .A(data_in[3]), .B(data_in[14]), .ZN(n11) );
  XNOR2_X1 U7 ( .A(data_in[13]), .B(n10), .ZN(n5) );
  XNOR2_X1 U9 ( .A(n12), .B(n22), .ZN(n13) );
  XOR2_X1 U10 ( .A(data_in[11]), .B(data_in[4]), .Z(n12) );
  XNOR2_X1 U12 ( .A(data_in[6]), .B(data_in[5]), .ZN(n22) );
  XOR2_X1 U13 ( .A(data_in[6]), .B(data_in[5]), .Z(n23) );
  XNOR2_X1 U19 ( .A(n20), .B(n21), .ZN(n24) );
  XNOR2_X1 U22 ( .A(n14), .B(n15), .ZN(n25) );
  XNOR2_X1 U24 ( .A(n5), .B(n6), .ZN(n27) );
endmodule


module headerdecoder ( data_in, headeriscorrect, parityiscorrect );
  input [14:0] data_in;
  input parityiscorrect;
  output headeriscorrect;
  wire   n5, n7, n8, n9, n10;

  AND4_X1 U1 ( .A1(n10), .A2(n8), .A3(n9), .A4(n7), .ZN(headeriscorrect) );
  NOR2_X1 U2 ( .A1(data_in[8]), .A2(data_in[6]), .ZN(n5) );
  AND2_X1 U3 ( .A1(n5), .A2(data_in[10]), .ZN(n7) );
  AND3_X1 U4 ( .A1(data_in[12]), .A2(data_in[11]), .A3(data_in[13]), .ZN(n8)
         );
  AND3_X1 U5 ( .A1(data_in[4]), .A2(data_in[14]), .A3(data_in[5]), .ZN(n9) );
  AND3_X1 U6 ( .A1(data_in[9]), .A2(data_in[7]), .A3(parityiscorrect), .ZN(n10) );
endmodule


module rx_top ( rx_link_in, clk, rst_n, rx_valid, rx_error, rx_data );
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n;
  output rx_valid, rx_error;
  wire   parityiscorrect, headeriscorrect, n2;

  rx_fsm u1 ( .rx_link_in(rx_link_in), .clk(clk), .rst_n(rst_n), .rx_valid(
        rx_valid), .rx_error(rx_error), .parityiscorrect(n2), 
        .headeriscorrect(headeriscorrect), .rx_data(rx_data) );
  paritycheck u2 ( .data_in(rx_link_in), .parityiscorrect(parityiscorrect) );
  headerdecoder y3 ( .data_in(rx_link_in), .headeriscorrect(headeriscorrect), 
        .parityiscorrect(parityiscorrect) );
  CLKBUF_X1 U10 ( .A(parityiscorrect), .Z(n2) );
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

