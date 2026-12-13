# Lesson 5: UART Transmitter

## Module

| Module | Description |
|---|---|
| `uart_tx` | uart_tx is a module that sends one byte over a single wire, one bit at a time. |

The start bit tells the receiver that a new byte is beginning, and the stop bit tells it that the byte has ended.

## UART frame

The line `tx` is 1 when idle. Each byte is sent as 10 bits, and each bit lasts `CLKS_PER_BIT` clock cycles (434 for a 50 MHz clock at 115200 baud):

```
tx: ‾‾‾‾‾|___|d0 |d1 |d2 |d3 |d4 |d5 |d6 |d7 |‾‾‾|‾‾‾‾‾
    idle start  <---- 8 data bits, LSB first ---->  stop idle
```

## Ports

| Port | Direction | Description |
|---|---|---|
| `clk`, `rst` | input | clock and synchronous reset |
| `start` | input | 1 for one cycle to send `data` (ignored while `busy` is 1) |
| `data[7:0]` | input | the byte to send |
| `tx` | output | the serial line |
| `busy` | output | 1 while a byte is being sent |

## FSM

| State | `tx` | Duration | Next |
|---|---|---|---|
| IDLE | 1 | until `start` = 1 | START (copy `data` into `buffer`) |
| START | 0 | `CLKS_PER_BIT` cycles | DATA |
| DATA | `buffer[bit_idx]` | `CLKS_PER_BIT` cycles per bit, 8 bits | STOP |
| STOP | 1 | `CLKS_PER_BIT` cycles | IDLE |

## Verification

The testbench (`tb/tb_uart_tx.v`, `CLKS_PER_BIT = 16`) works like a real receiver: it waits for the start bit and samples the middle of each bit. It also checks that every change on `tx` happens exactly on a bit boundary, that `busy` lasts 10 bits, and that a `start` pulse in the middle of a frame is ignored.

Result: 16 bytes sent and decoded correctly, including the string `HELLO`.

## How to run (Icarus Verilog)

```
iverilog -o sim tb/tb_uart_tx.v uart_tx.v
vvp sim
```

## What I learned

- A UART sends a byte over one wire: start bit (0), 8 data bits (LSB first), stop bit (1).
- One `always` block can hold the state, a cycle counter (`cnt`) and a bit counter (`bit_idx`).
- `=` assigns and `==` compares; `!=` means "not equal".
- Count `begin` and `end` in every state: they must match.
