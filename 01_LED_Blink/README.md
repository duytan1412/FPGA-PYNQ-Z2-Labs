# 01 LED blink

One of four LEDs is on and moves one place every second.

The one-second step comes from [`tick_gen`](../common/tick_gen.v): a counter that raises an enable for one clock. No divided clock is made, so every flop runs on the 125 MHz board clock and Vivado can time all of it.

| File | |
|---|---|
| [`led_blink.v`](led_blink.v) | Design |
| [`tb_led_blink.sv`](tb_led_blink.sv) | Three full turns, each LED on for exactly the right number of clocks, reset between clock edges: 62 checks |
| [`constraints.xdc`](constraints.xdc) | Pins, 8 ns clock, timing exceptions |

BTN0 is reset. LD0 to LD3 show the pattern.
