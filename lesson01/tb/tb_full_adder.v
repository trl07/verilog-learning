`timescale 1ns/1ps
module tb_full_adder;
  reg a, b, cin; wire sum, cout; integer i, errors = 0;
  reg [1:0] expected;
  full_adder dut(.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
  initial begin
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, cin} = i[2:0]; #1;
      expected = a + b + cin;
      if ({cout, sum} !== expected) begin
        errors = errors + 1;
        $display("FAIL: a=%b b=%b cin=%b -> cout=%b sum=%b (expected cout=%b sum=%b)", a, b, cin, cout, sum, expected[1], expected[0]);
      end
    end
    if (errors == 0) $display("PASS: full_adder - all 8 cases correct");
    else $display("RESULT: %0d/8 cases wrong", errors);
    $finish;
  end
endmodule
