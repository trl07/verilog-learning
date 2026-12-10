# Lesson 1: Combinational Logic

## Modules

| Module | Description |
|---|---|
| `mux2` | A 2-to-1 multiplexer. It selects one of two inputs based on `sel`: if `sel` is 0, `y` is `a`; if `sel` is 1, `y` is `b`. |
| `half_adder` | Adds two bits. `sum` is 1 when exactly one of `a` and `b` is 1, and `carry` is 1 when both `a` and `b` are 1. |
| `full_adder` | Adds three bits: `a`, `b` and the carry-in `cin`. It outputs `sum` and the carry-out `cout`. It is built from two `half_adder` modules. |

## How full_adder works

The full adder adds one column of a binary addition in two steps:

1. `h1` adds `a` and `b`. Its result is `s1`, and its carry is `c1`.
2. `h2` adds `s1` and `cin`. Its result is the final `sum`, and its carry is `c2`.

`cout` is 1 when either step produces a carry: `cout = c1 | c2`.

## Verification

Each module has a self-checking testbench in `tb/`. All tests pass:

- `mux2`: 8/8 cases
- `half_adder`: 4/4 cases
- `full_adder`: 8/8 cases

## How to run (Icarus Verilog)

```
iverilog -o sim tb/tb_full_adder.v full_adder.v half_adder.v
vvp sim
```

## What I learned

- I learned basic combinational logic by building the three modules above.
- How to connect modules together (module instantiation).
- How to find bugs by reading the FAIL messages from a testbench.
