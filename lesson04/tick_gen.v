module tick_gen #(parameter N = 4) (input clk, input rst, output tick);
 reg [15:0] cnt;
 always @(posedge clk) begin
  if (rst)
   cnt <= 0;
  else if (cnt == N-1)
   cnt <= 0;
  else 
   cnt <= cnt + 1;
 end

 assign tick = (cnt == N - 1);
endmodule
