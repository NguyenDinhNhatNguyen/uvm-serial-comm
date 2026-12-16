# uart_rx test plan

Rules R1 to Rn are in [spec.md](spec.md), written from the RTL.

Two verification items: the received byte matches the byte sent, and `o_data` is stable.

## Item 1: rx_data matches o_data

| ID | Check | Stimulus | Checker | Coverage | Priority | Status | Remark |
|---|---|---|---|---|---|---|---|
| 1.1 | Random bytes are received | 20 random bytes | `uart_sb` compare | `rx_data.cp_data` ranges | P0 | Done | PASS in regression 2026-12-16 |
| 1.2 | Corner bytes | 00, FF, 55, AA, 01, 80 first | `uart_sb` compare | `cp_data` corner bins | P0 | Done | PASS in regression 2026-12-16 |
| 1.3 | LSB first | 01 and 80 plus random | `uart_sb` compare | `cp_bit0..7`, each 0 and 1 | P0 | Done | PASS in regression 2026-12-16 |
| 1.4 | Back-to-back frames | `idle_bits = 0` | `uart_sb` compare | `cp_gap` zero | P0 | Done | PASS in regression 2026-12-16 |
| 1.5 | Idle gaps 1 to 10 bit times | `idle_bits` in 1..10 | `uart_sb` compare | `cp_gap` short, long | P0 | Done | PASS in regression 2026-12-16 |
| 1.6 | No lost or extra frames | all tests | `uart_sb` fifo empty at end, error on actual with empty ref | none | P0 | Done | PASS in regression 2026-12-16 |
| 1.7 | Stop bit is 1 when `o_valid` is high | all frames | `uart_slave_monitor` | none | P0 | Done | PASS in regression 2026-12-16 |

## Item 2: o_data stable

| ID | Check | Checker | Coverage | Priority | Status | Remark |
|---|---|---|---|---|---|---|
| 2.1 | `o_data` stable when `o_valid` rises | SVA `A_DATA_STABLE_VALID` | `C_VALID` | P0 | Done | PASS in regression 2026-12-16 |
| 2.2 | `o_data` holds until the next start bit | SVA `A_DATA_HOLD` | `C_HOLD` | P0 | Done | PASS in regression 2026-12-16 |
| 2.3 | `o_valid` is a one-clock pulse | SVA `A_VALID_PULSE` | `C_VALID` | P0 | Done | PASS in regression 2026-12-16 |
| 2.4 | No X or Z on `o_data` when valid | SVA `A_DATA_KNOWN` | `C_VALID` | P0 | Done | PASS in regression 2026-12-16 |
| 2.5 | False start bit shorter than half a bit is ignored | `uart_slave_monitor` glitch check, `uart_sb` | `cg_err.cp_glitch_len` short 10..20, long 21..40 | P0 | Done | PASS in regression 2026-12-16 |

## Error injection (`uart_err_test`)

Every 4th random byte is sent with flipped bits (`err_mask` is not zero) while the reference keeps the original byte. The scoreboard must report `Expected MISMATCH` for it and `UVM_ERROR` only when an injected error is not detected.

## Open items

| ID | Item | Note | Priority | Status | Remark |
|---|---|---|---|---|---|
| O1 | Reset in the middle of an operation, then normal operation again | not covered by `uart_rx` tests yet | P1 | Not started | |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 12 Done, 0 In progress, 1 Not started.
