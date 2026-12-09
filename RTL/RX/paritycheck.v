module paritycheck(
input[14:0] data_in,
output parityiscorrect
);
wire [10:0] data_payload = data_in[14:4];
wire[3:0] paritybits=data_in[3:0];
wire [3:0] calculatedparity;
wire [3:0]syndrome;

assign calculatedparity[3] = data_payload[0] ^ data_payload[1] ^ data_payload[2] ^ data_payload[4] ^ data_payload[6] ^ data_payload[7] ^ data_payload[10];
assign calculatedparity[2] = data_payload[2] ^ data_payload[3] ^ data_payload[4] ^ data_payload[5] ^ data_payload[7] ^ data_payload[9] ^ data_payload[10];
assign calculatedparity[1] = data_payload[1] ^ data_payload[2] ^ data_payload[3] ^ data_payload[4] ^ data_payload[6] ^ data_payload[8] ^ data_payload[9];
assign calculatedparity[0] = data_payload[0] ^ data_payload[1] ^ data_payload[2] ^ data_payload[3] ^ data_payload[5] ^ data_payload[7] ^ data_payload[8];

assign syndrome=calculatedparity^paritybits;


assign parityiscorrect=(syndrome==4'b0000)?1'b1:1'b0;




endmodule