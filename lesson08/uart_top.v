module uart_top #(parameter CLKS_PER_BIT = 434) (
  input clk,
  input rst,
  input wr_en,
  input [7:0] din,
  output full,
  output tx,
  input rx,
  output [7:0] rx_data,
  output rx_valid
);
  wire [7:0] fifo_out;
  wire empty, busy;
  wire send = !empty && !busy;

  fifo u_fifo (.clk(clk), .rst(rst), .wr_en(wr_en), .din(din),
               .rd_en(send), .dout(fifo_out), .full(full), .empty(empty));

  uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx (.clk(clk), .rst(rst),
               .start(send), .data(fifo_out), .tx(tx), .busy(busy));

  uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx (.clk(clk), .rst(rst),
               .rx(rx), .data(rx_data), .valid(rx_valid));
endmodule
