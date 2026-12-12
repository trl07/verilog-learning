`timescale 1ns/1ps
module tb_seq101;
  reg clk = 0, rst = 1, din = 0; wire det;
  reg [2:0] hist; integer nbits, i, errors = 0, shown = 0, seed = 11, hits = 0; reg exp_det;
  reg [0:19] fixed = 20'b1010110100101101_0101;  // overlapping cases first
  seq101 dut(.clk(clk), .rst(rst), .din(din), .det(det));
  always #5 clk = ~clk;
  initial begin
    for (i = 0; i < 300; i = i + 1) begin
      @(negedge clk); #2;
      if (i < 2) begin rst = 1; din = 0; end
      else if (i < 22) begin rst = 0; din = fixed[i-2]; end
      else begin rst = ($random(seed) % 37 == 0); din = $random(seed); end
      @(posedge clk);
      if (rst) begin hist = 0; nbits = 0; end
      else begin hist = {hist[1:0], din}; nbits = nbits + 1; end
      exp_det = (!rst && nbits >= 3 && hist == 3'b101);
      #1;
      if (exp_det) hits = hits + 1;
      if (det !== exp_det) begin
        errors = errors + 1;
        if (shown < 6) begin shown = shown + 1; $display("FAIL: cycle %0d: rst=%b din=%b last3=%b -> det=%b (expected %b)", i, rst, din, hist, det, exp_det); end
      end
    end
    if (errors == 0) $display("PASS: seq101 - all 300 cycles correct (%0d detections, overlapping included)", hits);
    else $display("RESULT: %0d/300 cycles wrong", errors);
    $finish;
  end
endmodule
