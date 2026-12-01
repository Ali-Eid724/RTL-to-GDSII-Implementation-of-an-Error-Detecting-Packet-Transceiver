module TX_Fsm #(parameter [10:0] HDR_DATA = 11'h7EB) (
input clk,
input Rst_n,
input [10:0] tx_data,
input [14:0] Hdr_codeword,
input [14:0] Pay_codeword,
input tx_start,
output reg tx_busy,
output reg [10:0] Pay_reg,
output reg [14:0] tx_link_out);

// states
localparam IDLE = 2'b00, Send_Head = 2'b01, Send_Pay = 2'b11;

reg [1:0] P_State, N_State;

// Present State Logic
always@(posedge clk or negedge Rst_n) begin

    if(~Rst_n) begin

      P_State <= IDLE;
      Pay_reg <= 11'b0;
    end
    else begin

      P_State <= N_State;

      if(P_State == IDLE && tx_start) begin
         Pay_reg <= tx_data;
      end
    end
end


// next state logic

always@(*) begin

  if(~Rst_n) begin
    N_State = IDLE;
  end

  else begin
    case(P_State)

      IDLE: begin
        N_State = tx_start ? Send_Head : IDLE;
      end

      Send_Head: begin
        N_State = Send_Pay;
      end

      Send_Pay: begin
        if(tx_start)
           N_State = Send_Head;
        else
           N_State = IDLE;
      end

      default: begin
         N_State = IDLE;
      end
    endcase
   end
 end


 // output logic

 always @(*) begin
        tx_busy     = 1'b0;
        tx_link_out = 15'h0000;

        case (P_State)
            IDLE: begin
                tx_busy     = 1'b0;
                tx_link_out = 15'h0000;
            end
            Send_Head: begin
                tx_busy     = 1'b1;
                tx_link_out = Hdr_codeword;
            end
            Send_Pay: begin
                tx_busy     = 1'b1;
                tx_link_out = Pay_codeword;
            end
            default: begin
                tx_busy     = 1'b0;
                tx_link_out = 15'h0000;
            end
        endcase
    end
endmodule