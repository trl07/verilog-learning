`timescale 1ns/1ps
module tb_half_adder;
  reg a, b; wire sum, carry; integer i, errors = 0;
  half_adder dut(.a(a), .b(b), .sum(sum), .carry(carry));
  initial begin
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i[1:0]; #1;
      if ({carry, sum} !== a + b) begin
        errors = errors + 1;
        $display("FAIL: a=%b b=%b -> carry=%b sum=%b (expected carry=%b sum=%b)", a, b, carry, sum, (a&b), (a^b));
      end
    end
    if (errors == 0) $display("PASS: half_adder - all 4 cases correct");
    else $display("RESULT: %0d/4 cases wrong", errors);
    $finish;
  end
endmodule
