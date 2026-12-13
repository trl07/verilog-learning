module uart_tx #(parameter CLKS_PER_BIT = 434) (
  input clk, input rst, input start, input [7:0] data,
  output tx, output busy);
  localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;
  reg [1:0] state;
  reg [15:0] cnt;      // counts clock cycles inside one bit
  reg [2:0] bit_idx;   // which data bit is being sent (0..7)
  reg [7:0] buffer;    // copy of data

  always @(posedge clk) begin
    if (rst) begin
      state <= IDLE; cnt <= 0; bit_idx <= 0;
    end else begin
      case (state)
        IDLE: if (start) begin buffer <= data; cnt <= 0; state <= START; end

        START: if (cnt == CLKS_PER_BIT-1) begin cnt <= 0; bit_idx <= 0; state <= DATA; end
               else cnt <= cnt + 1;

        DATA: if (cnt == CLKS_PER_BIT-1) begin 
                 cnt <= 0;
              if (bit_idx == 7) state <= STOP;
              else bit_idx <= bit_idx + 1;
                 end
              else cnt <= cnt + 1; 

        STOP: if (cnt == CLKS_PER_BIT-1) begin
                 cnt <= 0;
                 state <= IDLE;
              end 
              else cnt <= cnt + 1;
        default: state <= IDLE;
      endcase
    end
  end

  assign tx   = (state == START) ? 1'b0 :
                (state == DATA) ? buffer[bit_idx] : 1'b1; 
  assign busy = (state != IDLE);
endmodule
