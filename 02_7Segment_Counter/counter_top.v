`timescale 1ns / 1ps

// 0000 to 9999 on the display, one count every 0.1 s.
module counter_top #(
    parameter integer STEP = 12_500_000,        // 0.1 s at 125 MHz
    parameter integer HOLD = 125_000            // 1 ms per display digit
)(
    input  wire       clk,
    input  wire       reset_btn,
    output wire [6:0] segment,
    output wire [3:0] digit
);

    wire        reset, step;
    wire [15:0] value;

    reset_sync                sync    (.clk(clk), .reset_btn(reset_btn), .reset(reset));
    tick_gen #(.PERIOD(STEP)) timer   (.clk(clk), .reset(reset), .tick(step));
    bcd_counter               counter (.clk(clk), .reset(reset), .enable(step), .value(value));
    seg7_mux #(.HOLD(HOLD))   display (.clk(clk), .reset(reset), .value(value),
                                       .segment(segment), .digit(digit));

endmodule
