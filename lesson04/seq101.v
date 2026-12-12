module seq101 (input clk, input rst, input din, output det);
 localparam S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
 reg [1:0] state, next;

 always @(posedge clk) begin
  if (rst)
   state <= S0;
  else 
   state <= next;
 end

 always @(*) begin
  case (state)
   S0: next = din ? S1 : S0;
   S1: next = din ? S1 : S2;
   S2: next = din ? S3 : S0;
   S3: next = din ? S1 : S2;
   default: next = S0;
  endcase
 end

 assign det = (state == S3);
endmodule
