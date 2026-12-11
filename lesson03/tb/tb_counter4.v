`timescale 1ns/1ps
module tb_counter4;
  reg clk = 0, rst = 1, en = 0; wire [3:0] q; reg [3:0] exp_q; integer i, errors = 0, shown = 0, seed = 7;
  counter4 dut(.clk(clk), .rst(rst), .en(en), .q(q));
  always #5 clk = ~clk;
  initial begin
    for (i = 0; i < 80; i = i + 1) begin
      @(negedge clk); #2;
      if (i < 2)       begin rst = 1; en = 0; end          // reset first
      else if (i < 22) begin rst = 0; en = 1; end          // count 20 times (wraps past 15)
      else             begin rst = ($random(seed) % 9 == 0); en = $random(seed); end
      @(posedge clk);
      if (rst) exp_q = 4'd0; else if (en) exp_q = exp_q + 4'd1;
      #1;
      if (q !== exp_q) begin
        errors = errors + 1;
        if (shown < 6) begin shown = shown + 1; $display("FAIL: cycle %0d: rst=%b en=%b -> q=%0d (expected %0d)", i, rst, en, q, exp_q); end
      end
    end
    if (errors == 0) $display("PASS: counter4 - all 80 clock cycles correct (including wrap 15 -> 0)");
    else $display("RESULT: %0d/80 cycles wrong", errors);
    $finish;
  end
endmodule
