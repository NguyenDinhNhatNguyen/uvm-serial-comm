# spi_master test plan

Rules R1 to Rn are in [spec.md](spec.md), written from the RTL.

| ID | Check | Stimulus | Checker | Priority | Status | Remark |
|---|---|---|---|---|---|---|
| O1 | Tx word appears on `mosi_pad_o`, MSB first | `LSB = 0`, lengths 1 to 128 | `spi_out_sb` | P0 | Done | PASS in regression 2026-12-16 |
| O2 | Tx word appears on `mosi_pad_o`, LSB first | `LSB = 1`, lengths 1 to 128 | `spi_out_sb` | P0 | Done | PASS in regression 2026-12-16 |
| O3 | `Tx_NEG` selects the edge where `mosi_pad_o` changes | both values | `spi_out_sb` (samples the opposite edge) | P0 | Done | PASS in regression 2026-12-16 |
| O4 | Number of `sclk_pad_o` pulses equals the character length | all transfers | `spi_out_sb` bit count | P0 | Done | PASS in regression 2026-12-16 |
| O5 | The selected `ss_pad_o` line is low, the others high | one-hot `SS`, `ASS = 1` | `spi_out_sb` (`ss_seen` equals the inverted `SS`) | P0 | Done | PASS in regression 2026-12-16 |
| O6 | Transfer completes (`GO_BSY` clears) | all transfers | `spi_driver` timeout fatal | P0 | Done | PASS in regression 2026-12-16 |
| I1 | Rx registers hold the word shifted in on `miso_pad_i`, MSB first | `LSB = 0` | `spi_in_sb` | P0 | Done | PASS in regression 2026-12-16 |
| I2 | Same, LSB first | `LSB = 1` | `spi_in_sb` | P0 | Done | PASS in regression 2026-12-16 |
| I3 | `Rx_NEG` selects the sampling edge | both values | `spi_in_sb` | P0 | Done | PASS in regression 2026-12-16 |
| I4 | Only the `char_len` low bits of Rx are compared | all lengths | `spi_in_sb` (mask) | P0 | Done | PASS in regression 2026-12-16 |

Directed transfers: lengths 8, 1, 32, 33, 64, 128, 7, 127 with the 8 combinations of `LSB`, `Tx_NEG`, `Rx_NEG`. Then random transfers with `DIVIDER` in 1 to 7.

Bug injection: `dut/bugs/spi_shift_bug.v` swaps the Tx bit order. `spi_out_sb` must report mismatches.

## Open items

| ID | Item | Note | Priority | Status | Remark |
|---|---|---|---|---|---|
| O2 | One wait state per APB access, PSLVERR always 0 (spec R1) | not checked yet | P1 | Not started | |
| O3 | Writes to CTRL, DIVIDER, SS ignored during a transfer (spec R2) | not checked yet | P1 | Not started | |
| O1 | Reset in the middle of an operation, then normal operation again | not covered by `spi_master` tests yet | P1 | Not started | |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 10 Done, 0 In progress, 3 Not started.
