`timescale 1ns/1ps
module tb_mux2;
  reg a, b, sel; wire y; integer i, errors = 0;
  mux2 dut(.a(a), .b(b), .sel(sel), .y(y));
  initial begin
    for (i = 0; i < 8; i = i + 1) begin
      {sel, a, b} = i[2:0]; #1;
      if (y !== (sel ? b : a)) begin
        errors = errors + 1;
        $display("FAIL: sel=%b a=%b b=%b -> y=%b (expected %b)", sel, a, b, y, (sel ? b : a));
      end
    end
    if (errors == 0) $display("PASS: mux2 - all 8 cases correct");
    else $display("RESULT: %0d/8 cases wrong", errors);
    $finish;
  end
endmodule
