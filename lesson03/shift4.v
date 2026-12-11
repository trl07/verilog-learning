module shift4(input clk, input rst, input din, output reg [3:0] q);
always @(posedge clk) begin 
if (rst)
 q <= 0;
else 
 q <= {q[2:0], din};
end
endmodule
