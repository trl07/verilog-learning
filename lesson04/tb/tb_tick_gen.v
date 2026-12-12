`timescale 1ns/1ps
module tb_tick_gen;
  reg clk = 0, rst = 1; wire t4, t10, t434; integer errors = 0;
  tick_gen #(.N(4))   u4  (.clk(clk), .rst(rst), .tick(t4));
  tick_gen #(.N(10))  u10 (.clk(clk), .rst(rst), .tick(t10));
  tick_gen #(.N(434)) u434(.clk(clk), .rst(rst), .tick(t434));
  always #5 clk = ~clk;
  task check(input integer n, input integer cyc, input t, inout integer last, inout integer cnt);
    begin
      if (t) begin
        cnt = cnt + 1;
        if (last < 0 && cyc > n) begin errors = errors + 1; $display("FAIL N=%0d: first tick at cycle %0d (should be <= %0d)", n, cyc, n); end
        if (last >= 0 && cyc - last != n) begin errors = errors + 1; if (errors < 8) $display("FAIL N=%0d: tick at cycle %0d, previous at %0d (gap %0d, expected %0d)", n, cyc, last, cyc-last, n); end
        last = cyc;
      end
    end
  endtask
  integer i, l4 = -1, l10 = -1, l434 = -1, c4 = 0, c10 = 0, c434 = 0;
  initial begin
    @(negedge clk); #2; rst = 1; @(negedge clk); #2; rst = 0;
    for (i = 1; i <= 2200; i = i + 1) begin
      @(posedge clk); #1;
      check(4, i, t4, l4, c4); check(10, i, t10, l10, c10); check(434, i, t434, l434, c434);
    end
    if (c4 < 2200/4 || c10 < 2200/10 || c434 < 2200/434) begin errors = errors + 1; $display("FAIL: too few ticks in 2200 cycles: N=4 got %0d (need %0d), N=10 got %0d (need %0d), N=434 got %0d (need %0d) - does cnt wrap back to 0?", c4, 2200/4, c10, 2200/10, c434, 2200/434); end
    if (errors == 0) $display("PASS: tick_gen - N=4 (%0d ticks), N=10 (%0d ticks), N=434 (%0d ticks), all 1 cycle wide, gaps exact", c4, c10, c434);
    else $display("RESULT: %0d errors", errors);
    $finish;
  end
endmodule
