`timescale 1ns/1ps
module tb_dff_rst;
  reg clk = 0, rst = 1, d = 1; wire q; reg exp_q; integer i, errors = 0, shown = 0, seed = 7;
  dff_rst dut(.clk(clk), .rst(rst), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin
    for (i = 0; i < 60; i = i + 1) begin
      @(negedge clk); #2;
      if (i == 0) begin rst = 1; d = 1; end
      else begin rst = ($random(seed) % 5 == 0); d = $random(seed); end
      @(posedge clk) exp_q = rst ? 1'b0 : d; #1;
      if (q !== exp_q) begin
        errors = errors + 1;
        if (shown < 6) begin shown = shown + 1; $display("FAIL: cycle %0d: rst=%b d=%b -> q=%b (expected %b)", i, rst, d, q, exp_q); end
      end
    end
    if (errors == 0) $display("PASS: dff_rst - all 60 clock cycles correct");
    else $display("RESULT: %0d/60 cycles wrong", errors);
    $finish;
  end
endmodule
