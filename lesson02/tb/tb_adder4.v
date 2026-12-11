`timescale 1ns/1ps
module tb_adder4;
  reg  [3:0] a, b; reg cin;
  wire [3:0] sum; wire cout;
  reg  [4:0] expected;
  integer i, errors = 0, shown = 0;
  adder4 dut(.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
  initial begin
    for (i = 0; i < 512; i = i + 1) begin
      {cin, a, b} = i[8:0]; #1;
      expected = a + b + cin;
      if ({cout, sum} !== expected) begin
        errors = errors + 1;
        if (shown < 8) begin
          shown = shown + 1;
          $display("FAIL: a=%b(%0d) b=%b(%0d) cin=%b -> cout=%b sum=%b (expected cout=%b sum=%b)",
                   a, a, b, b, cin, cout, sum, expected[4], expected[3:0]);
        end
      end
    end
    if (errors == 0) $display("PASS: adder4 - all 512 cases correct");
    else $display("RESULT: %0d/512 cases wrong (showing first %0d)", errors, shown);
    $finish;
  end
endmodule
