// UART receiver (8N1): idle 1, start 0, 8 data bits LSB first, stop 1
module uart_rx #(parameter CLKS_PER_BIT = 434) (   // 50 MHz / 115200 baud
  input clk,
  input rst,
  input rx,
  output reg [7:0] data,
  output reg valid           // 1-cycle pulse when a new byte is in data
);
  localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;
  reg [1:0]  state;
  reg [15:0] cnt;
  reg [2:0]  bit_idx;
  reg [7:0]  shift;
  reg rx_meta, rx_sync;

  // 2-flip-flop synchronizer
  always @(posedge clk) begin
    rx_meta <= rx;
    rx_sync <= rx_meta;
  end

  always @(posedge clk) begin
    if (rst) begin
      state <= IDLE; cnt <= 0; bit_idx <= 0; valid <= 0; data <= 0;
    end
    else begin
      valid <= 0;
      case (state)
        IDLE: if (rx_sync == 0) begin               // falling edge: start bit begins
                cnt <= 0;
                state <= START;
              end
        START: if (cnt == CLKS_PER_BIT/2 - 1) begin // half a bit: middle of start bit
                 cnt <= 0;
                 if (rx_sync == 0) begin bit_idx <= 0; state <= DATA; end
                 else state <= IDLE;                 // glitch, not a real start bit
               end
               else cnt <= cnt + 1;
        DATA: if (cnt == CLKS_PER_BIT - 1) begin    // one full bit: middle of next bit
                cnt <= 0;
                shift[bit_idx] <= rx_sync;
                if (bit_idx == 7) state <= STOP;
                else bit_idx <= bit_idx + 1;
              end
              else cnt <= cnt + 1;
        STOP: if (cnt == CLKS_PER_BIT - 1) begin    // middle of stop bit
                cnt <= 0;
                state <= IDLE;
                if (rx_sync == 1) begin              // valid stop bit: output the byte
                  data <= shift;
                  valid <= 1;
                end
              end
              else cnt <= cnt + 1;
        default: state <= IDLE;
      endcase
    end
  end
endmodule
