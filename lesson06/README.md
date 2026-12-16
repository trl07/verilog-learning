# Lesson 06: UART receiver (`uart_rx`)

`uart_rx` listens to one wire (`rx`), collects 8 bits into one byte, puts it on `data` and raises `valid` for exactly one clock cycle.

## Frame (8N1)

```
rx: 1 1 1 | 0 | d0 d1 d2 d3 d4 d5 d6 d7 | 1 | 1 1
    idle  start   8 data bits, LSB first  stop idle
```

## Ports

| Port | Dir | Width | Meaning |
|---|---|---|---|
| clk | in | 1 | Clock |
| rst | in | 1 | Synchronous reset |
| rx | in | 1 | Serial input line |
| data | out | 8 | Received byte |
| valid | out | 1 | 1-cycle pulse: new byte in `data` |

Parameter `CLKS_PER_BIT` = clock frequency / baud rate (434 for 50 MHz, 115200 baud).

## How it works

| State | Action | Next |
|---|---|---|
| IDLE | Wait for `rx_sync` = 0 | START |
| START | Count half a bit, check `rx_sync` is still 0 | DATA (or IDLE if it was a glitch) |
| DATA | Every full bit: store `rx_sync` in `shift[bit_idx]` | STOP after 8 bits |
| STOP | After one full bit: if `rx_sync` = 1, output `data` and pulse `valid` | IDLE |

- **Sampling in the middle of each bit.** The transmitter and receiver use different clocks, so bit edges drift. Waiting half a bit once, then one full bit each time, lands every sample in the middle of a bit, the safest point.
- **2-flip-flop synchronizer** (`rx_meta`, `rx_sync`): `rx` comes from outside the clock domain, so it passes through two flip-flops to avoid metastability.
- **Bad stop bit:** the byte is dropped and `valid` stays 0.

## Verification

Testbench `tb/tb_uart_rx.v` (CLKS_PER_BIT = 16) sends 20 bytes: 0x55, 0x00, 0xFF, 0x01, 0x80, "HELLO", 4 random bytes at +3% bit time and 4 at -3%. It also sends a 3-cycle glitch, a frame with a bad stop bit and two more bytes. It checks every byte and that `valid` lasts exactly one cycle.

```
PASS: 20 bytes received correctly (HELLO, +/-3% baud error), glitch ignored, bad stop bit rejected
```

## Run

```
iverilog -o sim tb/tb_uart_rx.v uart_rx.v
vvp sim
```

## What I learned

- Why a receiver samples in the middle of each bit, and how half-bit + full-bit counting gets there.
- `if (...) begin ... end else ...;`: the `else` always comes after `end`.
- Each `case` item takes one statement; group several with `begin ... end`.
- Synchronizing an asynchronous input with two flip-flops.
