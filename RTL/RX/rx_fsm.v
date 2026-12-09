module rx_fsm(
input [14:0]rx_link_in,
input clk,
input rst_n,
output rx_valid,
output rx_error,
input parityiscorrect,
input headeriscorrect,
output[10:0] rx_data
);
wire is_idle;
reg cs,ns;
localparam waitforheader = 1'b0;
    localparam datacatch     = 1'b1;

always@(posedge clk or negedge rst_n) begin
if(!rst_n)
cs<=waitforheader;
else
cs<=ns;
end

always@(*)begin
case(cs)
waitforheader:begin
if(headeriscorrect )
ns=datacatch;
else
ns=waitforheader;
end
datacatch:begin
ns=waitforheader;
end
default:
ns=waitforheader;
endcase
end


assign is_idle = (rx_link_in == 15'h0000);
assign rx_valid=((cs==waitforheader&& headeriscorrect) || (cs==datacatch &&parityiscorrect))?1'b1:1'b0;
assign rx_error=(cs == waitforheader && !is_idle && !headeriscorrect) || (cs == datacatch && !parityiscorrect)?1'b1:1'b0;
assign rx_data=(cs==datacatch && parityiscorrect)?rx_link_in[14:4]:11'b0; 



endmodule