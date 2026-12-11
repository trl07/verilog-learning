# Lesson 2: Vectors and a 4-bit Adder

## Modules

| Module | Description |
|---|---|
| `adder4` | Adds two 4-bit numbers and a carry-in `cin`. It outputs a 4-bit `sum` and a carry-out `cout`. |
| `mux2_4` | A 4-bit 2-to-1 multiplexer. If `sel` is 0, `y` is `a`; if `sel` is 1, `y` is `b`. |

## How adder4 works

`adder4` is a ripple-carry adder made of four `full_adder` instances, one for each bit. The carry-out of each full adder goes into the carry-in of the next one through `c1`, `c2` and `c3`, so the carry moves from bit 0 (the LSB) to bit 3 (the MSB). The carry-out of the last full adder becomes `cout`.

## Verification

Each module has a self-checking testbench in `tb/`. All tests pass:

- `adder4`: 512/512 cases
- `mux2_4`: 512/512 cases

## How to run (Icarus Verilog)

`adder4` reuses `full_adder` and `half_adder` from Lesson 1:

```
iverilog -o sim tb/tb_adder4.v adder4.v ../lesson01/full_adder.v ../lesson01/half_adder.v
vvp sim
```

## What I learned

- How to use vectors such as `[3:0]` and select a single bit like `a[0]`.
- How to build a bigger circuit by reusing smaller modules.
- Why the final carry-out matters: 15 + 1 = 16 needs a fifth bit (overflow).
