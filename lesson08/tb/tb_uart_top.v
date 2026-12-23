`timescale 1ns/1ps
module tb_uart_top;
  localparam CPB = 16;
  reg clk = 0, rst = 1, wr_en = 0;
  reg [7:0] din = 0;
  wire full, line, rx_valid;
  wire [7:0] rx_data;
  // loopback: tx is wired straight to rx
  uart_top #(.CLKS_PER_BIT(CPB)) dut (.clk(clk), .rst(rst), .wr_en(wr_en), .din(din), .full(full),
       .tx(line), .rx(line), .rx_data(rx_data), .rx_valid(rx_valid));
  always #5 clk = ~clk;

  reg [7:0] exp [0:255];
  integer wr = 0, rd = 0, errors = 0, i, saw_full = 0;
  reg [39:0] hello = "HELLO";

  task push(input [7:0] b);          // write one byte in one clock cycle
    begin
      wr_en = 1; din = b;
      if (full) saw_full = 1; else begin exp[wr] = b; wr = wr + 1; end
      @(negedge clk); wr_en = 0;
    end
  endtask
  task drain(input integer cycles);  // wait until every byte came back
    begin
      i = 0;
      while (rd < wr && i < cycles) begin @(negedge clk); i = i + 1; end
      repeat (20*CPB) @(negedge clk);
    end
  endtask

  always @(negedge clk) if (!rst && rx_valid) begin
    if (rd < 5) $write("%c", rx_data);
    if (rd == 4) $write("\n");
    if (rd >= wr) begin errors = errors + 1; $display("FAIL: extra byte %h", rx_data); end
    else if (rx_data !== exp[rd]) begin
      errors = errors + 1; if (errors < 6) $display("FAIL: byte %0d expected %h got %h", rd, exp[rd], rx_data); end
    rd = rd + 1;
  end

  initial begin
    repeat (3) @(negedge clk); rst = 0; @(negedge clk);
    for (i = 4; i >= 0; i = i - 1) push(hello[i*8 +: 8]);   // 5 bytes in 5 cycles
    drain(5*12*CPB);
    begin : burst integer k; for (k = 0; k < 24; k = k + 1) push($random); end  // overfills the FIFO
    drain(24*12*CPB);
    if (!saw_full) begin errors = errors + 1; $display("FAIL: full never went high"); end
    if (rd != wr) begin errors = errors + 1; $display("FAIL: sent %0d bytes, received %0d", wr, rd); end
    if (errors == 0) $display("PASS: %0d bytes looped back in order (HELLO + burst that fills the FIFO)", rd);
    else $display("FAILED with %0d errors", errors);
    $finish;
  end
endmodule
