# 03 Button up/down counter

BTN1 counts up, BTN2 counts down, the display shows 0 to F. One press is one count, however long the button is held.

| File | |
|---|---|
| [`updown_top.v`](updown_top.v) | Design |
| [`../common/debounce.v`](../common/debounce.v) | Two-flop synchronizer, 20 ms filter, one pulse per press |
| [`tb_updown_top.sv`](tb_updown_top.sv) | Presses bouncing buttons and reads the display: wrap in both directions, a long hold, a short glitch, 23 checks |
| [`constraints.xdc`](constraints.xdc) | Pins, 8 ns clock, timing exceptions |

The bounces in the testbench last a few nanoseconds and are not aligned to the clock, like a real contact.

BTN0 is reset.
