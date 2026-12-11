# Lesson 3: Sequential Logic

## Modules

| Module | Description |
|---|---|
| `dff` | `dff` is a module that copies `d` to `q` on each rising edge of the clock. |
| `dff_rst` | `dff_rst` is a D flip-flop with a synchronous reset: if `rst` is 1, `q` becomes 0; otherwise, `q` takes the value of `d`. |
| `counter4` | `counter4` is a 4-bit counter. On each rising edge of the clock, `q` becomes 0 if `rst` is 1, increases by 1 if `en` is 1, and keeps its value if `en` is 0. |
| `shift4` | `shift4` is a 4-bit shift register. On each rising edge of the clock, it shifts `q` to the left by one bit, drops the old `q[3]`, and puts `din` into `q[0]`. |

## Verification

Each module has a self-checking testbench in `tb/`. Inputs change between clock edges, and the outputs are checked right after each rising edge. All tests pass:

- `dff`: 40/40 clock cycles
- `dff_rst`: 60/60 clock cycles
- `counter4`: 80/80 clock cycles (including the wrap from 15 to 0)
- `shift4`: 60/60 clock cycles

## How to run (Icarus Verilog)

```
iverilog -o sim tb/tb_counter4.v counter4.v
vvp sim
```

## What I learned

- Sequential logic has memory: it only updates on the rising edge of the clock (`always @(posedge clk)`).
- Use `output reg` and non-blocking assignments (`<=`) for flip-flops.
- Every `begin` needs an `end`, and every statement needs a `;`.
- Without a reset, a flip-flop starts as unknown (`x`) in simulation.
