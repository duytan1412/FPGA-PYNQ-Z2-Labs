# FPGA Labs on PYNQ-Z2: RTL, Self-Checking Tests and Timing

[![Verilog CI](https://github.com/duytan1412/FPGA-PYNQ-Z2-Labs/actions/workflows/ci.yml/badge.svg)](https://github.com/duytan1412/FPGA-PYNQ-Z2-Labs/actions/workflows/ci.yml)

Four Verilog designs for the PYNQ-Z2 board (Zynq-7000 `xc7z020clg400-1`). Each one has a self-checking testbench and meets timing after routing at the board's 125 MHz clock.

| Lab | Simulation | LUTs | Flops | Setup slack | Hold slack |
|---|---|---|---|---|---|
| [01 LED blink](01_LED_Blink): one-second step, rotating LED | 62 checks | 21 | 34 | 4.012 ns | 0.160 ns |
| [02 7-segment counter](02_7Segment_Counter): 0000 to 9999, four digits | 10,001 counts read back | 61 | 74 | 3.339 ns | 0.122 ns |
| [03 Up/down counter](03_Button_UpDown_Counter): bouncing buttons, one count per press | 23 checks | 78 | 89 | 4.264 ns | 0.122 ns |
| [04 Vending machine](04_Vending_Machine): six-state FSM with change and refund | 167 checks in 10 scenarios | 199 | 168 | 2.901 ns | 0.122 ns |

## Vending machine

![State diagram](docs/vending_fsm.svg)

The machine takes coins of 5, 10 and 20 and sells items at 15, 25 and 30. The [rules](docs/vending_contract.md) also say what happens when two inputs arrive in the same clock.

The testbench found two bugs, both fixed:

- **Refund too large.** With 5 in the machine, a cancel and a 20 coin in the same clock paid back 25. The state logic gave cancel priority, but the balance logic still added the coin.
- **Credit stuck.** After a balance-too-low error the machine went back to IDLE with money still inside, so it ignored the next item choice.

![Cancel and a 20 coin in the same clock, before and after the fix](docs/cancel_refund.svg)

CI puts each bug back and checks that the testbench catches it.

## Timing

![Setup slack of every endpoint in the four labs](docs/timing_slack.svg)

- **One clock.** Slow logic runs on enable pulses instead of divided clocks, so every flop is timed against the 8 ns clock.
- **Buttons and switches** are asynchronous. Each goes through two flops, and the path up to the first flop is a false path. So are the paths to the LEDs and the display.
- **Reset** asserts at once and releases on a clock edge. Its release is the worst setup path in labs 01, 02 and 04. In lab 03 it is the carry chain of a button debouncer.
- **Check the netlist too.** One run of lab 04 met timing with only 32 of its 168 flops, because synthesis had dropped the state machine. A repeat of that run kept all 168 and the cause is still unknown. [`build.tcl`](vivado/build.tcl) now counts the flops after routing and stops if any are missing. Tying off one flop in lab 01 on purpose makes it stop.

Vivado's methodology check is clean. The only DRC warning says that the Zynq processor is not used. Reports for each lab are in [`vivado/reports`](vivado/reports).

## Run it

Simulation, with Python 3 and Icarus Verilog:

```bash
python scripts/run_tests.py
```

Timing, with Vivado, one lab at a time:

```bash
vivado -mode batch -source vivado/build.tcl -tclargs 04_Vending_Machine out
```

## Scope

Simulated, then synthesized, placed and routed. These versions have not been loaded onto the board.

Bi Duy Tan · [github.com/duytan1412](https://github.com/duytan1412) · [MIT License](LICENSE)
