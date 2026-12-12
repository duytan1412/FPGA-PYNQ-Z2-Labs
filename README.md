# FPGA Labs on PYNQ-Z2 (Verilog)

Four small Verilog designs targeting the PYNQ-Z2 board (Xilinx Zynq-7000, `xc7z020clg400-1`, 125 MHz clock). Labs 01, 02 and 04 include pin constraints; labs 01, 03 and 04 include testbenches that run on open-source Icarus Verilog. The main design is a vending-machine FSM with a self-checking regression and a fault-injection run.

Target audience: reviewers of a junior digital design / Design Verification profile.

## Labs

| # | Lab | What it shows | Simulation |
|---|---|---|---|
| 01 | [LED Blink](01_LED_Blink) | Clock divider, shift-register LED pattern | Testbench prints the LED pattern |
| 02 | [7-Segment Counter](02_7Segment_Counter) | 10 Hz tick, BCD counter, 4-digit display multiplexing | No testbench (lint only) |
| 03 | [Button Up/Down Counter](03_Button_UpDown_Counter) | Two button-debounce implementations, 4-bit counter (no pin constraints yet) | Two testbenches, not self-checking |
| 04 | [Vending Machine](04_Vending_Machine) | 6-state FSM, balance and change arithmetic, cancel/refund | Self-checking, with fault injection |

## Vending machine

![Vending machine FSM](docs/vending_machine_fsm.png)

[`04_Vending_Machine/vending_machine.v`](04_Vending_Machine/vending_machine.v) accepts coins of 5, 10 and 20 units and sells three items priced 15, 25 and 30.

| Rule | Behaviour |
|---|---|
| Overflow | A coin that would push the balance above 99 is rejected, not clipped |
| Insufficient balance | Error flag is raised and the balance is kept |
| Cancel | Refunds the balance. While waiting for coins it has priority over a coin or selection in the same cycle; once an item is being selected or dispensed, cancel is ignored |
| Empty selection | Ignored |
| Reset | Clears state and balance |

## Quick start

Requirements: Python 3 and [Icarus Verilog](https://github.com/steveicarus/iverilog) (`iverilog`, `vvp`) on `PATH`.

```bash
python scripts/run_portable.py --output out
```

If Icarus is not on `PATH`, pass `--iverilog <path>` and `--vvp <path>`. The runner writes only to the chosen output directory (`out/` is git-ignored) and exits non-zero on any compile error, simulation error, timeout or missing pass marker.

The other testbenches run from PowerShell:

```powershell
scripts\run_sim.ps1 -Lab all      # or: led, button, vending
```

## What the regression checks

[`04_Vending_Machine/tb_vending_contract.sv`](04_Vending_Machine/tb_vending_contract.sv) checks the balance, dispense and change outputs across nine directed scenarios: a purchase of each of the three items (exactly one dispense, correct change), insufficient balance followed by refund, overflow rejection, empty selection, reset, and cancel arriving together with a coin, with and without existing balance.

The runner then reuses the same build with `+FAULT`, which corrupts the balance value seen by the checker (the DUT is unchanged). That run must stop at the `coin balance` checker.

## Results

Run on 2026-12-12, Icarus Verilog 13.0 (Windows build). Logs: [`sim_results/portable_regression.txt`](sim_results/portable_regression.txt) (contract regression, with tool versions and source hashes) and [`sim_results/lab_testbenches.txt`](sim_results/lab_testbenches.txt) (the other testbenches and the lab 02 compile).

| Test | Result |
|---|---|
| Vending contract regression | 9 scenarios, 133 checks passed |
| Fault-injection run | Detected (1 of 1) |
| Vending directed testbench ([`tb_vending_machine.v`](04_Vending_Machine/tb_vending_machine.v)) | 8 of 8 tests passed |
| LED blink testbench | Runs to completion, LED pattern `0001 → 0010 → 0100 → 1000` repeats |
| Button testbenches (2) | Run to completion; no pass/fail check and no waveform dump (open them in a simulator with a waveform viewer) |
| Lab 02 RTL | Compiles cleanly with `iverilog -g2012` |

### A bug this regression found

With a balance of 5, a cancel and a 20-unit coin in the same cycle refunded 25: the next-state logic gave cancel priority, but the output logic still added the coin. The fix makes cancel gate coin and selection handling. Details: [`docs/vending_contract.md`](docs/vending_contract.md).

## Timing analysis

The repository includes the Vivado flow used to check timing, but **no timing result for the current RTL**:

- [`tools/report_timing.tcl`](tools/report_timing.tcl) generates timing and utilization reports from an implemented Vivado run. No Vivado project is included: create one from the lab sources and run implementation. Then, from the directory that holds the `.xpr` file, pass the project name without `.xpr` (example for a project named `vending`); reports go to `reports/`:
  `vivado -mode batch -source path/to/FPGA-PYNQ-Z2-Labs/tools/report_timing.tcl -tclargs vending impl_1`
- [`tools/collect_timing.py`](tools/collect_timing.py) extracts WNS/TNS from a timing summary report:
  `python path/to/FPGA-PYNQ-Z2-Labs/tools/collect_timing.py reports/timing_summary.rpt`
- [`docs/timing_report.png`](docs/timing_report.png) is a Vivado timing summary screenshot from February 2026, taken on an earlier revision of the vending machine. The RTL has changed since, so it is kept as an example of the flow only.
- [`docs/timing_report_example.txt`](docs/timing_report_example.txt) is a hand-made sample input for the parser, not a tool-generated report.

Notes: [how I debug timing violations](HOW_I_DEBUG_TIMING.md), [simulation pass vs timing pass](docs/simulation_vs_timing.md).

## Repository layout

```text
01_LED_Blink/              RTL, testbench, XDC
02_7Segment_Counter/       RTL, XDC
03_Button_UpDown_Counter/  RTL, two testbenches
04_Vending_Machine/        RTL, two testbenches, XDC, waveform
scripts/run_portable.py    One-command vending regression with fault injection
scripts/run_sim.ps1        Runs the lab testbenches with Icarus
scripts/check_claims.py    Blocks unsupported wording in the docs
tools/                     Vivado Tcl report script, timing report parser
sim_results/               Logs of the latest simulation runs
docs/                      FSM diagram, design notes, walkthrough video
```

A recorded simulation walkthrough is in [`docs/FPGA_Simulation_walkthrough.mp4`](docs/FPGA_Simulation_walkthrough.mp4).

## Limitations

- Simulation only for the current revision: synthesis, timing analysis and board bring-up have not been re-run.
- The vending inputs are modelled as synchronous one-cycle pulses; there is no coin-acceptor handshake, button debounce or input synchronizer on that design.
- Labs 01 and 03 have testbenches without pass/fail checks; lab 02 has none.
- CI ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) runs only the vending directed testbench.

## Author and license

Bi Duy Tan — [github.com/duytan1412](https://github.com/duytan1412). Released under the [MIT License](LICENSE).
