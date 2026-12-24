# FPGA Labs on PYNQ-Z2 (Verilog)

[![Verilog CI](https://github.com/duytan1412/FPGA-PYNQ-Z2-Labs/actions/workflows/ci.yml/badge.svg)](https://github.com/duytan1412/FPGA-PYNQ-Z2-Labs/actions/workflows/ci.yml)

Four Verilog course labs for the PYNQ-Z2 board (Zynq-7000 `xc7z020clg400-1`, 125 MHz clock), from an LED blinker to a vending-machine controller.

| Lab | Design | Simulation |
|---|---|---|
| [01 LED blink](01_LED_Blink) | Clock divider, rotating LED pattern | Testbench prints the pattern |
| [02 7-segment counter](02_7Segment_Counter) | 10 Hz tick, 4-digit BCD counter, display multiplexing | RTL and pin constraints only |
| [03 Up/down counter](03_Button_UpDown_Counter) | Two-stage synchronizer, two button-debounce versions, 4-bit counter | Two testbenches |
| [04 Vending machine](04_Vending_Machine) | 6-state FSM with balance, change and refund | Self-checking, 133 checks in 9 scenarios |

## Vending machine

![Vending machine FSM](docs/vending_machine_fsm.png)

Coins of 5, 10 and 20; items at 15, 25 and 30.

- A coin that would push the balance above 99 is rejected.
- Too little balance raises an error and keeps the money.
- Cancel refunds the balance and wins over a coin or selection in the same cycle.

**Bug found by the testbench:** with a balance of 5, a cancel and a 20 coin in the same cycle refunded 25. The next-state logic gave cancel priority but the output logic still added the coin. Cancel now blocks the coin. More in the [transaction rules](docs/vending_contract.md).

## Timing in Vivado

![Vivado timing summary](docs/timing_report.png)

Vivado timing summary of the vending machine from February 2026: WNS +3.889 ns, WHS +0.152 ns, no failing endpoints. The RTL changed after this run (the cancel fix above).

[`tools/report_timing.tcl`](tools/report_timing.tcl) writes timing and utilization reports from an implemented Vivado run, and [`tools/collect_timing.py`](tools/collect_timing.py) reads WNS and TNS from the report:

```bash
vivado -mode batch -source tools/report_timing.tcl -tclargs <project> impl_1
python tools/collect_timing.py reports/timing_summary.rpt
```

## Run the simulations

Python 3 and [Icarus Verilog](https://github.com/steveicarus/iverilog):

```bash
python scripts/run_portable.py --output out      # vending machine, with an injected fault that must be caught
```

```powershell
scripts\run_sim.ps1 -Lab all                     # the other testbenches
```

Logs: [vending regression](sim_results/portable_regression.txt), [lab testbenches](sim_results/lab_testbenches.txt).

Bi Duy Tan · [github.com/duytan1412](https://github.com/duytan1412) · [MIT License](LICENSE)
