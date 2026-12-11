`timescale 1ns/1ps
module tb_shift4;
  reg clk = 0, rst = 1, din = 0; wire [3:0] q; reg [3:0] exp_q; integer i, errors = 0, shown = 0, seed = 7;
  shift4 dut(.clk(clk), .rst(rst), .din(din), .q(q));
  always #5 clk = ~clk;
  initial begin
    for (i = 0; i < 60; i = i + 1) begin
      @(negedge clk); #2;
      if (i == 0) begin rst = 1; din = 1; end
      else begin rst = ($random(seed) % 15 == 0); din = $random(seed); end
      @(posedge clk);
      if (rst) exp_q = 4'd0; else exp_q = {exp_q[2:0], din};
      #1;
      if (q !== exp_q) begin
        errors = errors + 1;
        if (shown < 6) begin shown = shown + 1; $display("FAIL: cycle %0d: rst=%b din=%b -> q=%b (expected %b)", i, rst, din, q, exp_q); end
      end
    end
    if (errors == 0) $display("PASS: shift4 - all 60 clock cycles correct");
    else $display("RESULT: %0d/60 cycles wrong", errors);
    $finish;
  end
endmodule
