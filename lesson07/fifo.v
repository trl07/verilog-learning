module fifo #(parameter WIDTH = 8, parameter DEPTH = 16, parameter ADDR = 4) (
  input clk,
  input rst,
  input wr_en,
  input [WIDTH-1:0] din,
  input rd_en,
  output [WIDTH-1:0] dout,
  output full,
  output empty
);
  reg [WIDTH-1:0] mem [0:DEPTH-1];   // storage
  reg [ADDR-1:0]  wr_ptr, rd_ptr;    // next slot to write, head of queue
  reg [ADDR:0]    count;             // number of stored words (0..DEPTH)

  wire do_wr = wr_en && !full;
  wire do_rd = rd_en && !empty;

  always @(posedge clk) begin
    if (rst) begin
      wr_ptr <= 0; rd_ptr <= 0; count <= 0;
    end
    else begin
      if (do_wr) begin
        mem[wr_ptr] <= din;
        wr_ptr <= wr_ptr + 1;
      end
      if (do_rd) begin
        rd_ptr <= rd_ptr + 1;
      end
      case ({do_wr, do_rd})
        2'b10: count <= count + 1;
        2'b01: count <= count - 1;
      endcase
    end
  end

  assign dout = mem[rd_ptr];
  assign full = (count == DEPTH);
  assign empty = (count == 0);
endmodule
