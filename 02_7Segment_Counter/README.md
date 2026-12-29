# 02 7-segment counter

Counts 0000 to 9999 in decimal, ten counts per second, on a four-digit display.

| File | |
|---|---|
| [`counter_top.v`](counter_top.v) | Top level |
| [`bcd_counter.v`](bcd_counter.v) | Four decimal digits with carry |
| [`../common/seg7_mux.v`](../common/seg7_mux.v) | Lights one digit at a time, 1 ms each |
| [`tb_counter_top.sv`](tb_counter_top.sv) | Reads the display after each of 10,001 counts, through 9999 and back to 0001 |
| [`constraints.xdc`](constraints.xdc) | Pins, 8 ns clock, timing exceptions |

The testbench does not look inside the counter. It decodes the segment pins with [`seg7_reader`](../common/seg7_reader.sv), which also fails if two digits are ever on together.

BTN0 is reset. The display uses Pmod B for the segments and Pmod A for the digit selects, both active low.
