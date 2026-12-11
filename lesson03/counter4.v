module counter4(input clk, input rst, input en, output reg [3:0] q);
always @(posedge clk) begin 
 if (rst)
  q <= 0;
 else if (en)
  q <= q + 1;
end
endmodule
