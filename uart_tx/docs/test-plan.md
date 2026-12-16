# uart_tx test plan

Rules R1 to Rn are in [spec.md](spec.md), written from the RTL.

| ID | Check | Stimulus | Checker | Coverage | Priority | Status | Remark |
|---|---|---|---|---|---|---|---|
| T1 | The sent byte appears on `o_Tx_Serial` | random bytes | `utx_sb` compare | `tx_data.cp_data` | P0 | Done | PASS in regression 2026-12-16 |
| T2 | Corner bytes | 00, FF, 55, AA, 01, 80 first | `utx_sb` compare | `cp_data` corner bins | P0 | Done | PASS in regression 2026-12-16 |
| T3 | LSB first | 01, 80 and random | `utx_sb` compare | `cp_bit0..7`, each 0 and 1 | P0 | Done | PASS in regression 2026-12-16 |
| T4 | Back-to-back and spaced frames | `idle_clks` 0, 1 to 5, 6 to 200 | `utx_sb` compare | `cp_gap` | P0 | Done | PASS in regression 2026-12-16 |
| T5 | Start bit is 0 and stop bit is 1 | all frames | `utx_monitor` | none | P0 | Done | PASS in regression 2026-12-16 |
| T6 | Every bit lasts `CLKS_PER_BIT` clocks | all frames | SVA `A_LOW_WIDTH`, `A_HIGH_WIDTH` | none | P0 | Done | PASS in regression 2026-12-16 |
| T7 | Line is high when not active | all | SVA `A_IDLE_HIGH` | none | P0 | Done | PASS in regression 2026-12-16 |
| T8 | Start bit 2 clocks after `i_Tx_DV` | all frames | SVA `A_START_LATENCY` | `C_FRAME` | P0 | Done | PASS in regression 2026-12-16 |
| T9 | `o_Tx_Active` high for 10 bit times | all frames | SVA `A_ACTIVE_LEN` | `C_FRAME` | P0 | Done | PASS in regression 2026-12-16 |
| T10 | `o_Tx_Done` 2 clock pulse, not while active | all frames | SVA `A_DONE_PULSE`, `A_NO_DONE_WHILE_ACTIVE` | `C_DONE` | P0 | Done | PASS in regression 2026-12-16 |
| T11 | `i_Tx_DV` during a frame is ignored | extra pulse with another byte in the middle of a frame | `utx_sb` (an extra frame has no reference) | `cg_busy`, `C_DV_BUSY` | P0 | Done | PASS in regression 2026-12-16 |
| T12 | No lost or extra frames | all tests | `utx_sb` fifo empty at the end | none | P0 | Done | PASS in regression 2026-12-16 |

T6 to T10 are derived from the RTL source. The RTL has no written timing specification.

Bug injection: `dut/bugs/transmitter_bug.v` reverses the data bit order (T1 to T3 must fail). `dut/bugs/transmitter_bug_timing.v` shortens each data bit by one clock (T6 and T9 must fail).

## Open items

| ID | Item | Note | Priority | Status | Remark |
|---|---|---|---|---|---|
| O1 | Reset in the middle of an operation, then normal operation again | not covered by `uart_tx` tests yet | P1 | Not started | |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 12 Done, 0 In progress, 1 Not started.
