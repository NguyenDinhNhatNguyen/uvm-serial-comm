# uart_fifo test plan

The rules U1 to U8 are in [spec.md](spec.md). One test, `uf_demo_test`, runs a directed part and then random clocks. The testbench drives the push, pop and clear pins one clock at a time, and plays serial frames on `rxd` in the background of the clock items (bit time 8 system clocks).

## Checks

| Check | Where | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| At every clock: `txd`, the four FIFO flags, the three sticky flags, and `rx_dout` (when not empty) equal the model (two queues, a transmitter and a receiver state machine with bit counters) | scoreboard, `CLOCK` lines | U1 to U8 | P0 | Done | PASS in regression 2026-12-16 |
| Every byte that the model receives from `rxd` equals the byte the testbench sent, in order, including the bytes that are dropped by a full FIFO | scoreboard, `RX byte` lines | U4, U5, U8 | P0 | Done | PASS in regression 2026-12-16 |
| Flags are never X, `tx_full` and `tx_empty` never both 1, same for `rx_full` and `rx_empty`, `tx_ovf` stays after it is set until a clear | SVA `A_KNOWN`, `A_TX_FLAGS`, `A_RX_FLAGS`, `A_STICKY` | U1, U2, U7 | P0 | Done | PASS in regression 2026-12-16 |

## Directed scenarios

| Id | Scenario | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| U1 | Pop of an empty receive FIFO | U6 | P0 | Done | PASS in regression 2026-12-16 |
| U2 | One byte, then 0x00, 0xFF, 0x3C, 0x81 on `txd`, wait for idle | U3 | P0 | Done | PASS in regression 2026-12-16 |
| U3 | 18 pushes in a row: the FIFO fills, the last push is dropped, `tx_ovf` set, then cleared | U2, U7 | P0 | Done | PASS in regression 2026-12-16 |
| U4 | Push into a full FIFO in the same clock as `clr_flags`: the flag stays set | U2 | P0 | Done | PASS in regression 2026-12-16 |
| U5 | Receive single bytes, back to back, with gaps of 1 and 2 bit times | U4, U8 | P0 | Done | PASS in regression 2026-12-16 |
| U6 | 17 frames without a pop: the receive FIFO is full, the 17th byte is dropped, `rx_ovf` set, then cleared | U5, U7 | P0 | Done | PASS in regression 2026-12-16 |
| U7 | Pop and receive at the same time, pops spread over a burst of received bytes | U6 | P0 | Done | PASS in regression 2026-12-16 |
| U8 | Frames with the stop bit 0, then good frames, clear | U5 | P0 | Done | PASS in regression 2026-12-16 |
| U9 | Reset in the middle of work, then a normal receive | U1 | P0 | Done | PASS in regression 2026-12-16 |
| U10 | Random push, pop, clear, serial frames (some with a bad stop bit, some with gaps), push with pop in the same clock | all | P0 | Done | PASS in regression 2026-12-16 |

## Coverage

| Group | Content |
|---|---|
| `cg_tx` | transmit FIFO fill at a push: empty, middle, 15, full (dropped) |
| `cg_rx` | receive FIFO fill when a byte arrives: empty, middle, 15, full (dropped), byte value (0x00, 0xFF, other) |
| `cg_pop` | pop of an empty FIFO, pop of data, pop with a push in the same clock |
| `cg_flags` | each sticky flag set, each flag cleared, clear with a new event in the same clock |
| `cg_frame` | a start bit right after the previous stop bit, or after a gap |

## Bug injection

| BUG | File | Change | Expected to be caught by |
|---|---|---|---|
| 1 | `uart_fifo_bug_ovf.sv` | `clr_flags` does not clear `rx_ovf` | `CLOCK` check (flag) after U6 |
| 2 | `uart_fifo_bug_full.sv` | the receive FIFO drops a byte at 15 entries | `CLOCK` check (flags and data), U6 |

## Pass criteria

Normal run: `UVM_ERROR` 0, simulator errors (assertion failures) 0, coverage 100 percent. Bug runs: `UVM_ERROR` above 0.

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 13 Done, 0 In progress, 0 Not started.
