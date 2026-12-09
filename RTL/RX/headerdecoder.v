module headerdecoder(
input [14:0] data_in,
output reg headeriscorrect,
input parityiscorrect
);
wire[10:0] header;
assign header=data_in[14:4];

always@(*)begin
headeriscorrect = 1'b0;
if(header==11'h7EB && parityiscorrect)begin
headeriscorrect=1'b1;
end
end

endmodule