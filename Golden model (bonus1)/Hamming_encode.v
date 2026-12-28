
module hamm_encode_11(
input [10:0] Data_in,
output [14:0] Code_word
);


// parity bits 
wire P3, P2, P1, P0;

assign P3 = Data_in[0] ^ Data_in[1] ^ Data_in[2] ^ Data_in[4] ^ Data_in[6] ^ Data_in[7] ^ Data_in[10];


assign P2 = Data_in[2] ^ Data_in[3] ^ Data_in[4] ^ Data_in[5] ^ Data_in[7] ^ Data_in[9] ^ Data_in[10];


assign P1 = Data_in[1] ^ Data_in[2] ^ Data_in[3] ^ Data_in[4] ^ Data_in[6] ^ Data_in[8] ^ Data_in[9];


assign P0 = Data_in[0] ^ Data_in[1] ^ Data_in[2] ^ Data_in[3] ^ Data_in[5] ^ Data_in[7] ^ Data_in[8];




// output 
assign Code_word = {Data_in, P3, P2, P1, P0};

endmodule 

