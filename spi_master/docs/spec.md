# spi_master specification

DUT: OpenCores SPI Master core (Simon Srot), APB interface added by Mark Peryer, LGPL v2.1 or later, used unchanged. The original core document is "SPI Master core specification, rev 0.7". This file lists what the RTL in `dut/` does with the defines it is built with, read from the code. The test plan points to these rules.

Build defines (`dut/spi_defines.v`): `SPI_DIVIDER_LEN_16`, `SPI_MAX_CHAR_128`, `SPI_SS_NB_8`.

## Interface

| Port | Dir | Width | Description |
|---|---|---|---|
| `PCLK`, `PRESETN` | in | 1 | APB clock, active-low asynchronous reset |
| `PADDR` | in | 5 | byte address, register select is `PADDR[4:2]` |
| `PSEL`, `PENABLE`, `PWRITE` | in | 1 | APB control |
| `PWDATA`, `PRDATA` | in, out | 32 | APB data |
| `PREADY`, `PSLVERR` | out | 1 | APB response |
| `IRQ` | out | 1 | transfer done interrupt |
| `ss_pad_o` | out | 8 | slave selects, active low |
| `sclk_pad_o`, `mosi_pad_o` | out | 1 | serial clock and data out |
| `miso_pad_i` | in | 1 | serial data in |

## Registers

| `PADDR[4:2]` | Name | Access | Reset | Content |
|---|---|---|---|---|
| 0 to 3 | `RX0`..`RX3` / `TX0`..`TX3` | read RX, write TX | 0 | 128 bit shift register, word 0 holds bits 31:0 |
| 4 | `CTRL` | RW | 0 | bit 13 `ASS`, 12 `IE`, 11 `LSB`, 10 `Tx_NEG`, 9 `Rx_NEG`, 8 `GO_BSY`, 7 reserved, 6:0 `CHAR_LEN` |
| 5 | `DIVIDER` | RW | 0 | 16 bits |
| 6 | `SS` | RW | 0 | 8 bits, one per `ss_pad_o` line |

## Rules

| ID | Rule |
|---|---|
| R1 | Every APB access gets exactly one wait state: `PREADY` is a register set to `PSEL & PENABLE & ~PREADY`. `PSLVERR` is always 0 |
| R2 | Writes to `CTRL`, `DIVIDER` and `SS` are ignored while a transfer is in progress (`GO_BSY` = 1) |
| R3 | Writing `GO_BSY` = 1 starts a transfer of `CHAR_LEN` bits, `CHAR_LEN` = 0 means 128. `GO_BSY` clears itself at the end of the transfer |
| R4 | `sclk_pad_o` period is `2 x (DIVIDER + 1)` PCLK cycles (counter reloads with `DIVIDER` and toggles the clock when it reaches 0) |
| R5 | `LSB` = 0 sends and receives MSB first (bit `CHAR_LEN-1` first), `LSB` = 1 sends bit 0 first |
| R6 | `Tx_NEG` = 1 changes `mosi_pad_o` on the falling edge of `sclk_pad_o`, else on the rising edge. `Rx_NEG` = 1 samples `miso_pad_i` on the falling edge, else on the rising edge |
| R7 | `ss_pad_o = ~SS` when `ASS` = 0. When `ASS` = 1 the selected lines go low only while a transfer is in progress |
| R8 | With `IE` = 1, `IRQ` is set at the end of a transfer and cleared by the next completed APB access (any register) |
| R9 | After the transfer, the received bits are in `RX0`..`RX3`. Bits above `CHAR_LEN` are not specified by this file (TBD) and are masked by the testbench |

## Notes for verification

- R1 and R2 are not checked by the current tests: the open items in the test plan list them.
- R9: the masking is a testbench choice (test plan item I4), not a rule of the core document.
