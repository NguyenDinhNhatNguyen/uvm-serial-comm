# uart_rx specification

DUT: `dut/receiver.v` (MIT, Chandra prakash), used unchanged. This file describes what that RTL does, read from the code. It is the reference the test plan points to. Nothing here was taken from a datasheet.

## Interface

| Port | Dir | Width | Description |
|---|---|---|---|
| `i_Clock` | in | 1 | clock, all logic on the rising edge |
| `i_Rx_Serial` | in | 1 | serial line, idle high |
| `o_Rx_DV` | out | 1 | data valid pulse (`o_valid` in the testbench) |
| `o_Rx_Byte` | out | 8 | received byte (`o_data` in the testbench) |

Parameter `CLKS_PER_BIT` = clock frequency / baud rate. The testbench uses 87. There is no reset port: registers start from their initial values (`o_Rx_DV = 0`, `o_Rx_Byte = 0`, state IDLE).

## Rules

| ID | Rule |
|---|---|
| R1 | Frame format is 8N1: one start bit (0), 8 data bits LSB first, one stop bit. No parity |
| R2 | `i_Rx_Serial` goes through two flip-flops before the state machine, so the receiver reacts 2 clocks after the line changes |
| R3 | In IDLE, a 0 on the synchronized line starts a frame. The start bit is checked again after `(CLKS_PER_BIT-1)/2` clocks. If the line is 1 then, the receiver goes back to IDLE and reports nothing (false start) |
| R4 | Each data bit is sampled `CLKS_PER_BIT` clocks after the previous sample, that is near the middle of the bit. Bit 0 is received first |
| R5 | After the 8th data bit the receiver waits `CLKS_PER_BIT` clocks for the stop bit, then sets `o_Rx_DV` for one clock. The value of the stop bit is not checked: a frame with a 0 stop bit is still reported as valid |
| R6 | `o_Rx_Byte` keeps the last received byte until the next frame overwrites it bit by bit, starting at its first data bit sample |
| R7 | After `o_Rx_DV` the receiver spends one clock in CLEANUP, then returns to IDLE and can detect the next start bit |

## Notes for verification

- R5 means a framing error cannot be seen at the DUT outputs. The test plan checks the stop bit in the testbench monitor only.
- R6: `o_Rx_Byte` changes during the next frame, so the stable window is from `o_Rx_DV` to the first data sample of the next frame (test plan item 2.2).
- Maximum baud error the receiver tolerates: TBD, not measured.
