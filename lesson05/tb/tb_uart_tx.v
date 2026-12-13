`timescale 1ns/1ps
// Self-checking testbench for uart_tx (CLKS_PER_BIT = 16, clock period 10 ns)
// Decodes tx like a real receiver: waits for the start bit, samples the middle of each bit.
module tb_uart_tx;
  localparam C = 16, T = 10, BIT = C*T;
  reg clk = 0, rst = 1, start = 0; reg [7:0] data = 0; wire tx, busy;
  uart_tx #(.CLKS_PER_BIT(C)) dut(.clk(clk), .rst(rst), .start(start), .data(data), .tx(tx), .busy(busy));
  always #(T/2) clk = ~clk;

  reg [7:0] sent [0:31]; reg [7:0] got [0:31]; integer nsent = 0, ngot = 0, errors = 0, i, k, seed = 5;
  time t0; reg in_frame = 0; reg [7:0] b; reg ok_start, ok_stop;

  // ---- receiver model ----
  initial begin
    forever begin
      @(negedge tx); t0 = $time; in_frame = 1;
      #(BIT/2 + 3); ok_start = (tx === 1'b0);
      for (k = 0; k < 8; k = k + 1) begin #(BIT); b[k] = tx; end
      #(BIT); ok_stop = (tx === 1'b1);
      if (!ok_start) begin errors = errors + 1; $display("FAIL: frame %0d: start bit not 0 in the middle of the bit (start bit too short?)", ngot); end
      if (!ok_stop)  begin errors = errors + 1; $display("FAIL: frame %0d: stop bit is not 1", ngot); end
      if (ngot < 32) got[ngot] = b; ngot = ngot + 1;
      #(BIT/2 - 3 - T); in_frame = 0;   // end of stop bit (minus one clock)
    end
  end
  // every change of tx inside a frame must fall exactly on a bit boundary
  always @(tx) if (in_frame && $time != t0 && (($time - t0) % BIT) != 0) begin
    errors = errors + 1;
    if (errors < 10) $display("FAIL: tx changed %0d clock cycles after the start edge - not a multiple of %0d (bit length wrong?)", ($time - t0)/T, C);
  end

  task send(input [7:0] v);
    begin
      @(negedge clk); while (busy) @(negedge clk);
      data = v; start = 1; @(negedge clk); start = 0; data = ~v;
      if (!busy) begin errors = errors + 1; $display("FAIL: busy is not 1 one clock after start (byte %h)", v); end
      sent[nsent] = v; nsent = nsent + 1;
      // pulse start again in the middle of the frame: must be ignored
      repeat (3*C) @(negedge clk); data = 8'h3C; start = 1; @(negedge clk); start = 0;
      @(negedge clk); while (busy) @(negedge clk);
      if (($time - t0) < 10*BIT - T || ($time - t0) > 10*BIT + 2*T) begin errors = errors + 1; $display("FAIL: byte %h: busy stayed 1 for %0d cycles after the start edge (expected about %0d = 10 bits)", v, ($time - t0)/T, 10*C); end
    end
  endtask

  reg [39:0] hello = "HELLO";
  initial begin
    repeat (3) @(negedge clk); rst = 0; @(negedge clk);
    if (tx !== 1'b1) begin errors = errors + 1; $display("FAIL: tx must be 1 when idle (got %b)", tx); end
    if (busy !== 1'b0) begin errors = errors + 1; $display("FAIL: busy must be 0 when idle (got %b)", busy); end
    send(8'h55); send(8'h00); send(8'hFF); send(8'h01); send(8'h80); send(8'hA3);
    for (i = 4; i >= 0; i = i - 1) send(hello[8*i +: 8]);
    for (i = 0; i < 5; i = i + 1) send($random(seed));
    repeat (2*C) @(negedge clk);
    if (ngot != nsent) begin errors = errors + 1; $display("FAIL: sent %0d bytes but saw %0d frames on tx", nsent, ngot); end
    for (i = 0; i < nsent && i < ngot; i = i + 1)
      if (got[i] !== sent[i]) begin errors = errors + 1; $display("FAIL: byte %0d: sent %h (%b), received %h (%b)", i, sent[i], sent[i], got[i], got[i]); end
    if (errors == 0) begin
      $write("PASS: uart_tx - %0d bytes sent and decoded correctly: ", nsent);
      for (i = 6; i < 11; i = i + 1) $write("%c", got[i]); $display(" + 11 test bytes");
    end else $display("RESULT: %0d errors", errors);
    $finish;
  end
  initial begin #(400*BIT); $display("FAIL: timeout - is busy stuck at 1?"); $finish; end
endmodule
