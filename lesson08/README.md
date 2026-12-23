# Lesson 08: UART with transmit FIFO (`uart_top`)

`uart_top` connects the three blocks from the previous lessons into one working UART:

```
din -> [ fifo ] -> [ uart_tx ] -> tx
rx  -> [ uart_rx ] -> rx_data, rx_valid
```

Bytes can be written one per clock cycle. The FIFO holds them while the transmitter sends one at a time.

## Key signal

```verilog
wire send = !empty && !busy;
```

`send` starts the transmitter and removes the byte from the FIFO in the same cycle. It is high for one cycle per byte, so no byte is lost or sent twice.

## Verification

`tb/tb_uart_top.v` wires `tx` back to `rx` (loopback) with CLKS_PER_BIT = 16. It writes "HELLO" in 5 consecutive cycles, then a burst of random bytes that fills the FIFO, and checks that every accepted byte comes back in order.

```
HELLO
PASS: 22 bytes looped back in order (HELLO + burst that fills the FIFO)
```

## Run

```
iverilog -o sim tb/tb_uart_top.v uart_top.v ../lesson05/uart_tx.v ../lesson06/uart_rx.v ../lesson07/fifo.v
vvp sim
```
