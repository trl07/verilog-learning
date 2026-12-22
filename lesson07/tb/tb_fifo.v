`timescale 1ns/1ps
module tb_fifo;
  reg clk = 0, rst = 1, wr_en = 0, rd_en = 0;
  reg [7:0] din = 0;
  wire [7:0] dout; wire full, empty;
  fifo #(.WIDTH(8), .DEPTH(16), .ADDR(4)) dut (.clk(clk), .rst(rst), .wr_en(wr_en), .din(din),
       .rd_en(rd_en), .dout(dout), .full(full), .empty(empty));
  always #5 clk = ~clk;
  reg [7:0] model [0:15]; integer head = 0, tail = 0, cnt = 0;   // reference queue
  integer errors = 0, reads = 0, writes = 0, cyc, phase, fulls = 0, emptys = 0, both = 0;
  task check_flags;
    begin
      if (full !== (cnt == 16))  begin errors = errors + 1; if (errors < 6) $display("FAIL: full=%b but FIFO holds %0d", full, cnt); end
      if (empty !== (cnt == 0))  begin errors = errors + 1; if (errors < 6) $display("FAIL: empty=%b but FIFO holds %0d", empty, cnt); end
      if (cnt > 0 && dout !== model[head]) begin errors = errors + 1; if (errors < 6) $display("FAIL: dout=%h, expected %h", dout, model[head]); end
    end
  endtask
  initial begin
    repeat (3) @(posedge clk); rst = 0; @(negedge clk);
    check_flags;
    for (cyc = 0; cyc < 3000; cyc = cyc + 1) begin
      phase = cyc / 500;          // phases: fill, drain, random, fill, drain, random
      case (phase % 3)
        0: begin wr_en = ($random % 8) != 0; rd_en = ($random % 8) == 0; end   // mostly write -> hits full
        1: begin wr_en = ($random % 8) == 0; rd_en = ($random % 8) != 0; end   // mostly read  -> hits empty
        default: begin wr_en = $random; rd_en = $random; end
      endcase
      din = $random;
      @(posedge clk); #1;
      // update model with what SHOULD have happened at this edge
      begin : upd
        reg dw, dr;
        dw = wr_en && (cnt < 16); dr = rd_en && (cnt > 0);
        if (dw && dr) both = both + 1;
        if (wr_en && cnt == 16) fulls = fulls + 1;
        if (rd_en && cnt == 0) emptys = emptys + 1;
        if (dr) begin head = (head + 1) % 16; reads = reads + 1; end
        if (dw) begin model[tail] = din; tail = (tail + 1) % 16; writes = writes + 1; end
        cnt = cnt + dw - dr;
      end
      @(negedge clk);
      check_flags;
    end
    if (errors == 0)
      $display("PASS: %0d writes, %0d reads, %0d write-when-full ignored, %0d read-when-empty ignored, %0d read+write same cycle",
               writes, reads, fulls, emptys, both);
    else $display("FAILED with %0d errors", errors);
    $finish;
  end
endmodule
