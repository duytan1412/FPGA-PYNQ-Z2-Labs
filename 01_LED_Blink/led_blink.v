`timescale 1ns / 1ps

// One LED on, moving one place every STEP clocks.
module led_blink #(
    parameter integer STEP = 125_000_000        // 1 s at 125 MHz
)(
    input  wire       clk,
    input  wire       reset_btn,
    output reg  [3:0] led
);

    wire reset, step;

    reset_sync              sync  (.clk(clk), .reset_btn(reset_btn), .reset(reset));
    tick_gen #(.PERIOD(STEP)) timer (.clk(clk), .reset(reset), .tick(step));

    always @(posedge clk or posedge reset) begin
        if (reset)
            led <= 4'b0001;
        else if (step)
            led <= {led[2:0], led[3]};
    end

endmodule
