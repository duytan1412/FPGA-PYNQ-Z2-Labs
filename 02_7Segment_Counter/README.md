# 7-Segment Counter

PYNQ-Z2 7-segment display lab demonstrating multiplexing, digit extraction, and a slow tick generator.

## Files

| Item | Link |
|---|---|
| Top RTL | [`top.v`](./top.v) |
| Segment controller | [`seg7_control.v`](./seg7_control.v) |
| Digit logic | [`digits.v`](./digits.v) |
| Tick generator | [`tenHz_gen.v`](./tenHz_gen.v) |
| Constraints | [`constraints_pynq_z2.xdc`](./constraints_pynq_z2.xdc) |

## What it covers

- Display multiplexing and timing control.
- Modular RTL composition.
- FPGA board I/O constraints.

## Run

Build in Vivado with the constraints file; there is no testbench.
