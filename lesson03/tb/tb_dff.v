`timescale 1ns/1ps
module tb_dff;
  reg clk = 0, d = 0; wire q; reg exp_q; integer i, errors = 0, shown = 0, seed = 7;
  dff dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin
    for (i = 0; i < 40; i = i + 1) begin
      @(negedge clk); #2; d = $random(seed);
      @(posedge clk) exp_q = d; #1;
      if (q !== exp_q) begin
        errors = errors + 1;
        if (shown < 6) begin shown = shown + 1; $display("FAIL: cycle %0d: d=%b -> q=%b (expected %b)", i, d, q, exp_q); end
      end
    end
    if (errors == 0) $display("PASS: dff - all 40 clock cycles correct");
    else $display("RESULT: %0d/40 cycles wrong", errors);
    $finish;
  end
endmodule
