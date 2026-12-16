# spi_slave test plan

The rules S1 to S7 are in [spec.md](spec.md). One test, `ss_demo_test`, runs a directed part and then random frames. The testbench is the SPI master. The half period of `sclk` is 8 to 16 system clocks, and the master changes `mosi` one clock after the shift edge.

## Checks

| Check | Where | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| The bus decoder of the monitor, which uses only the pins, gives the byte the master sent (`mosi`) and the byte the slave sent (`miso`) | monitor | - | P0 | Done | PASS in regression 2026-12-16 |
| The `miso` byte equals `tx_data` | scoreboard, `MISO` lines | S3 | P0 | Done | PASS in regression 2026-12-16 |
| `rx_data` at every `rx_valid` equals the `mosi` byte on the bus | scoreboard, `RX` lines | S3, S4 | P0 | Done | PASS in regression 2026-12-16 |
| `rx_valid` comes within 6 clocks after the last sample edge, once per byte, never without a byte | scoreboard | S5, S7 | P0 | Done | PASS in regression 2026-12-16 |
| `rx_valid` is one clock wide | SVA `A_RXV_ONE` | S5 | P0 | Done | PASS in regression 2026-12-16 |
| `miso` is high impedance when `cs_n` has been high for 4 clocks | SVA `A_MISO_Z` | S6 | P0 | Done | PASS in regression 2026-12-16 |
| `rx_valid` is never X | SVA `A_RXV_KNOWN` | S1 | P0 | Done | PASS in regression 2026-12-16 |

## Directed scenarios

| Id | Scenario | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| S1 | Every mode with half periods 8, 9, 12, 16 | S3 | P0 | Done | PASS in regression 2026-12-16 |
| S2 | Byte values 0x00, 0xFF, 0xA5, 0x5A, 0x81 on both lines, every mode | S3 | P0 | Done | PASS in regression 2026-12-16 |
| S3 | Frames of 4 bytes and of 2 bytes, every mode | S4 | P0 | Done | PASS in regression 2026-12-16 |
| S4 | `cs_n` high after 1, 3, 7 and 11 bits, then a good frame, every mode | S7 | P0 | Done | PASS in regression 2026-12-16 |
| S5 | Idle time between frames | S2 | P0 | Done | PASS in regression 2026-12-16 |
| S6 | Random frames: mode, half period, 1 to 3 bytes, `tx_data`, some aborted | all | P0 | Done | PASS in regression 2026-12-16 |

## Coverage

| Group | Content |
|---|---|
| `cg_byte` | mode (0 to 3) crossed with first byte or a later byte of a frame |
| `cg_val` | class of the `mosi` byte (0x00, 0xFF, other) crossed with the class of `tx_data` |
| `cg_abort` | mode crossed with the abort point (1 bit, 2 to 7 bits, after a full byte) |

## Bug injection

| BUG | File | Change | Expected to be caught by |
|---|---|---|---|
| 1 | `spi_slave_bug_sample.sv` | the slave always samples on the leading edge | `RX` and `MISO` checks in modes 1 and 3 (the slave counts its bits on the wrong edge, so `rx_valid` comes at the wrong time) |
| 2 | `spi_slave_bug_miso.sv` | in the modes with `cpha` = 0 the first bit on `miso` is bit 6 | `MISO` check in modes 0 and 2 |

## Pass criteria

Normal run: `UVM_ERROR` 0, simulator errors (assertion failures) 0, coverage 100 percent. Bug runs: `UVM_ERROR` above 0.

## Open items

| ID | Item | Note | Priority | Status | Remark |
|---|---|---|---|---|---|
| O1 | Reset in the middle of an operation, then normal operation again | not covered by `spi_slave` tests yet | P1 | Not started | |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 13 Done, 0 In progress, 1 Not started.
