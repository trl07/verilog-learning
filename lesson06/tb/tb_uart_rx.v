`timescale 1ns/1ps
module tb_uart_rx;
  localparam CPB = 16;
  localparam BT = CPB*10;              // bit time in ns
  reg clk = 0, rst = 1, rx = 1;
  wire [7:0] data; wire valid;
  uart_rx #(.CLKS_PER_BIT(CPB)) dut (.clk(clk), .rst(rst), .rx(rx), .data(data), .valid(valid));
  always #5 clk = ~clk;               // 10 ns clock
  reg [7:0] q [0:63]; integer wr = 0, rd = 0, errors = 0, got = 0;
  reg [39:0] hello = "HELLO";
  integer i, k, bt;
  task send(input [7:0] b, input integer bitns, input stop_ok);
    begin
      if (stop_ok) begin q[wr] = b; wr = wr + 1; end
      rx = 0; #(bitns);
      for (k = 0; k < 8; k = k + 1) begin rx = b[k]; #(bitns); end
      rx = stop_ok ? 1'b1 : 1'b0; #(bitns);
      rx = 1; #(bitns);
      if (!stop_ok) #(2*bitns);
    end
  endtask
  // checker: every valid must match queue, and last exactly 1 cycle
  reg valid_d = 0;
  always @(posedge clk) begin
    valid_d <= valid;
    if (valid && valid_d) begin $display("FAIL: valid high for more than 1 cycle"); errors = errors + 1; end
    if (valid && !valid_d) begin
      if (rd >= wr) begin $display("FAIL: unexpected valid, data=%h", data); errors = errors + 1; end
      else begin
        if (data !== q[rd]) begin $display("FAIL: expected %h got %h", q[rd], data); errors = errors + 1; end
        rd = rd + 1; got = got + 1;
      end
    end
  end
  initial begin
    repeat (5) @(posedge clk); rst = 0; repeat (20) @(posedge clk);
    send(8'h55, BT, 1); send(8'h00, BT, 1); send(8'hFF, BT, 1); send(8'h01, BT, 1); send(8'h80, BT, 1);
    for (i = 4; i >= 0; i = i - 1) send(hello[i*8 +: 8], BT, 1);
    bt = (BT*103)/100; for (i = 0; i < 4; i = i + 1) send($random, bt, 1);
    bt = (BT*97)/100;  for (i = 0; i < 4; i = i + 1) send($random, bt, 1);
    rx = 0; repeat (3) @(posedge clk); rx = 1; repeat (3*CPB) @(posedge clk);   // glitch
    send(8'hA5, BT, 1);
    send(8'h3C, BT, 0);                                                         // bad stop bit
    send(8'hC3, BT, 1);
    repeat (3*CPB) @(posedge clk);
    if (rd != wr) begin $display("FAIL: received %0d of %0d bytes", rd, wr); errors = errors + 1; end
    if (errors == 0) $display("PASS: %0d bytes received correctly (HELLO, +/-3%% baud error), glitch ignored, bad stop bit rejected", got);
    else $display("FAILED with %0d errors", errors);
    $finish;
  end
  initial begin #20000000 $display("FAIL: timeout"); $finish; end
endmodule
