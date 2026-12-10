module full_adder(input a, input b, input cin, output sum, output cout);
  wire s1, c1, c2;   // 3 internal wires

  half_adder h1(.a(a), .b(b), .sum(s1), .carry(c1));
  half_adder h2(.a(s1), .b(cin), .sum(sum), .carry(c2));

  assign cout = c1 | c2;
endmodule
