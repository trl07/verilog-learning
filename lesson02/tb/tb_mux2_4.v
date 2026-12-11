`timescale 1ns/1ps
module tb_mux2_4;
  reg [3:0] a, b; reg sel; wire [3:0] y;
  integer i, errors = 0, shown = 0;
  mux2_4 dut(.a(a), .b(b), .sel(sel), .y(y));
  initial begin
    for (i = 0; i < 512; i = i + 1) begin
      {sel, a, b} = i[8:0]; #1;
      if (y !== (sel ? b : a)) begin
        errors = errors + 1;
        if (shown < 8) begin
          shown = shown + 1;
          $display("FAIL: sel=%b a=%b b=%b -> y=%b (expected %b)", sel, a, b, y, (sel ? b : a));
        end
      end
    end
    if (errors == 0) $display("PASS: mux2_4 - all 512 cases correct");
    else $display("RESULT: %0d/512 cases wrong (showing first %0d)", errors, shown);
    $finish;
  end
endmodule
