# Lesson 07: Synchronous FIFO (`fifo`)

`fifo` is a first-in, first-out queue. Bytes are written on one side and read on the other side in the same order. In the UART project it holds bytes while the slow transmitter is busy.

## Ports

| Port | Dir | Width | Meaning |
|---|---|---|---|
| clk | in | 1 | Clock |
| rst | in | 1 | Synchronous reset |
| wr_en | in | 1 | Request to write `din` |
| din | in | WIDTH | Data in |
| rd_en | in | 1 | Request to remove the word at the head |
| dout | out | WIDTH | Word at the head of the queue (valid when `empty` = 0) |
| full | out | 1 | No free slot |
| empty | out | 1 | No stored word |

Parameters: `WIDTH` = 8, `DEPTH` = 16, `ADDR` = 4 (`DEPTH` must equal 2^`ADDR`).

## How it works

- `wr_ptr` points to the next slot to write, `rd_ptr` to the head of the queue. Both wrap from 15 to 0.
- A write happens only when `wr_en && !full`, a read only when `rd_en && !empty`.
- `count` is the number of stored words: +1 on write only, -1 on read only, unchanged when both happen in the same cycle.
- The pointers are equal both when the FIFO is empty and when it is full, so `count` tells the two cases apart.

## Verification

`tb/tb_fifo.v` runs 3000 cycles of mostly-write, mostly-read and random traffic, and compares `dout`, `full` and `empty` with a reference queue every cycle.

```
PASS: 773 writes, 771 reads, 718 write-when-full ignored, 724 read-when-empty ignored, 274 read+write same cycle
```

## Run

```
iverilog -o sim tb/tb_fifo.v fifo.v
vvp sim
```
