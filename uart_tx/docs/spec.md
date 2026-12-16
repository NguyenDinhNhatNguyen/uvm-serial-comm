# uart_tx specification

DUT: `dut/transmitter.v` (MIT, Chandra prakash), used unchanged. This file describes what that RTL does, read from the code. It is the reference the test plan points to.

## Interface

| Port | Dir | Width | Description |
|---|---|---|---|
| `i_Clock` | in | 1 | clock, all logic on the rising edge |
| `i_Tx_DV` | in | 1 | start request, sampled only in IDLE |
| `i_Tx_Byte` | in | 8 | byte to send, captured with `i_Tx_DV` |
| `o_Tx_Active` | out | 1 | high while a frame is being sent |
| `o_Tx_Serial` | out | 1 | serial line, idle high |
| `o_Tx_Done` | out | 1 | end of frame flag |

Parameter `CLKS_PER_BIT` = clock frequency / baud rate. The RTL default is 2, the testbench overrides it to 87. There is no reset port: registers start from their initial values.

## Rules

| ID | Rule |
|---|---|
| R1 | Frame format is 8N1: start bit 0, 8 data bits LSB first, stop bit 1. No parity |
| R2 | In IDLE the line is driven high. When `i_Tx_DV` is 1 at a clock edge in IDLE, `i_Tx_Byte` is captured and `o_Tx_Active` goes high in the same edge |
| R3 | Every bit (start, data, stop) lasts `CLKS_PER_BIT` clocks |
| R4 | The captured byte is used for the whole frame. Changes of `i_Tx_Byte` after the capture have no effect |
| R5 | `i_Tx_DV` is ignored while a frame is in progress, it is not queued |
| R6 | At the end of the stop bit `o_Tx_Active` goes low and `o_Tx_Done` goes high. `o_Tx_Done` stays high for 2 clocks (the last stop-bit clock edge and the CLEANUP state set it, IDLE clears it) |
| R7 | After CLEANUP the transmitter is back in IDLE and accepts a new `i_Tx_DV` |

## Notes for verification

- R6: the comment in the RTL says "Stay here 1 clock", which is about the state, not about `o_Tx_Done`. The 2 clock width is what the RTL does and what the testbench checks.
- R5 is the busy behaviour checked by `utx_busy_test`.
