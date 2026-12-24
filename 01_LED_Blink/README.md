# LED Blink

Minimal PYNQ-Z2 RTL lab for clock division and LED output control.

## Files

| Item | Link |
|---|---|
| Top RTL | [`led_blink.v`](./led_blink.v) |
| Clock divider | [`clk_divider.v`](./clk_divider.v) |
| Testbench | [`tb_led_blink.v`](./tb_led_blink.v) |
| Constraints | [`constraints.xdc`](./constraints.xdc) |

## What it covers

- Verilog module decomposition.
- Counter-based clock division.
- Testbench that prints the LED pattern with a shortened clock divider.
- PYNQ-Z2 pin constraint usage.
- 125 MHz board clock constraint (create_clock -period 8.00) on pin H16.

## Run

```powershell
scripts\run_sim.ps1 -Lab led
```
