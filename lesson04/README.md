# Lesson 4: Parameters and Finite State Machines (FSM)

## Modules

| Module | Description |
|---|---|
| `tick_gen` | `tick_gen` is a module that counts clock cycles from 0 to N-1 and outputs a one-cycle tick every N cycles. `N` is a parameter, so the same module can make a tick every 4, 10 or 434 cycles. |
| `seq101` | `seq101` is a module that detects the bit sequence 101 in a serial input. It is a Moore FSM with four states, and it also detects overlapping sequences (for example, `10101` gives two detections). |

An FSM is a circuit that moves between a fixed set of states; the next state depends on the current state and the input.

## seq101 state table

| State | Meaning (bits seen) | din = 0 | din = 1 | det |
|---|---|---|---|---|
| S0 | nothing useful | S0 | S1 | 0 |
| S1 | `1` | S2 | S1 | 0 |
| S2 | `10` | S0 | S3 | 0 |
| S3 | `101` | S2 | S1 | 1 |

## Verification

Each module has a self-checking testbench in `tb/`. All tests pass:

- `tick_gen`: 2200 clock cycles with N = 4, 10 and 434 (550, 220 and 5 ticks); every tick is one cycle wide and the gaps are exact
- `seq101`: 300/300 clock cycles (fixed patterns with overlapping sequences, then random input and resets)

## How to run (Icarus Verilog)

```
iverilog -o sim tb/tb_seq101.v seq101.v
vvp sim
```

## What I learned

- A `parameter` makes a module reusable: `tick_gen #(.N(434))` sets N to 434.
- An FSM has three parts: a state register (`always @(posedge clk)`), next-state logic (`always @(*)` with `case` and `=`), and output logic.
- In a Moore FSM, the output depends only on the current state.
- `det = (state == S3)` compares a variable; `S3 - 1` is just a constant.
