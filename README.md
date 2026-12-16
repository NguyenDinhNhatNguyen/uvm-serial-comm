# uvm-serial-comm

UVM testbenches for serial peripherals: UART receiver, transmitter and FIFO UART, SPI master and slave, I2C master.

Part of [UVM-IP-Verification](https://github.com/NguyenDinhNhatNguyen/UVM-IP-Verification), split by topic. Same testbench style, scripts and license as the rest of the set.

Author: Nguyen Dinh Nhat Nguyen

The UART and SPI testbenches started as assignments for Special Topics in IC System Design 1 (CE434, Chuyên đề thiết kế hệ vi mạch 1), University of Information Technology (UIT), VNU-HCM.

UVM testbenches for small open-source IP blocks. Every testbench checks data with a reference and an actual path, prints clear `STIMULUS`, `EXPECTED`, `ACTUAL`, `MATCHED` or `MISMATCHED` lines, and has a bug-injection run that proves the testbench can fail.

| IP | Description | Status |
|---|---|---|
| [uart_rx](uart_rx) | UART receiver, 8N1, functional coverage, SVA, error injection | Done |
| [spi_master](spi_master) | OpenCores SPI master, APB side, outbound and inbound paths | Done |
| [uart_tx](uart_tx) | UART transmitter, SVA timing checks, busy-DV test, two bug-injection runs | Done |
| [i2c_master](i2c_master) | OpenCores I2C master, Wishbone side, open-drain bus with a slave model (NACK, repeated START, clock stretching), bus decoder, SVA, two bug-injection runs | Done |
| [spi_slave](spi_slave) | SPI slave (modes 0 to 3, multi byte frames, tri-state miso), own RTL, SPI master model with independent bus decoder, two bug-injection runs | Done |
| [uart_fifo](uart_fifo) | UART 8N1 with 16 byte transmit and receive FIFOs and sticky overflow and framing flags, own RTL, cycle accurate model, two bug-injection runs | Done |

## Tools

Tested with Questa 10.2c (local, UVM 1.1d): all IPs, with `./run_all.sh` giving 87 of 87 lines OK in the original repository before the split. Not rerun after the split. Questa 2021.2 was used for UART and SPI only. Not tested with other simulators.

## Run

All IPs in one command (normal runs and bug-injection runs, prints a table):

```
./run_all.sh              # about 10 to 15 minutes with Questa
./run_all.sh i2c_master  # only the IPs named
NSEED=5 ./run_all.sh      # 5 random seeds per normal test, seeds printed; a failing seed is rerun with WAVE=1 into logs/
```

Each IP has a script that needs no `make`:

```
cd <ip>/sim
./run_questa.sh <test_name>             # random seed
SEED=1 ./run_questa.sh <test_name>      # fixed seed
BUG=1 ./run_questa.sh <test_name>       # DUT with a deliberate bug, expects UVM_ERROR
WAVE=1 SEED=1 ./run_questa.sh <test_name>  # also logs all signals to vsim.wlf
```

The course-style `Makefile` is also kept: `source env.sh; cd sim; make compile_<ip>; make run test_name=<test_name>`.

Sample logs are in `<ip>/results/`. Each test prints `[CHECKPOINT] n. <step> ... PASS/FAIL` at the end of every phase, so a failing run shows in the log which phase went wrong.

## License

MIT for the testbench code and the RTL written for this repository, see [LICENSE](LICENSE). The third-party DUTs keep their own licenses, see [LICENSE-NOTES.md](LICENSE-NOTES.md).
