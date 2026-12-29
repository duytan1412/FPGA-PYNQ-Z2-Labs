`timescale 1ns / 1ps

// One-clock pulse every PERIOD clocks.
// Slow logic uses it as an enable, so every flop stays on the 125 MHz clock
// and no signal made by a flop is used as a clock.
module tick_gen #(
    parameter integer PERIOD = 125_000_000      // 1 s at 125 MHz
)(
    input  wire clk,
    input  wire reset,
    output reg  tick
);

    localparam integer WIDTH = $clog2(PERIOD);
    localparam [WIDTH-1:0] LAST = PERIOD[WIDTH-1:0] - 1'b1;

    reg [WIDTH-1:0] count;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            count <= 0;
            tick  <= 1'b0;
        end else if (count == LAST) begin
            count <= 0;
            tick  <= 1'b1;
        end else begin
            count <= count + 1'b1;
            tick  <= 1'b0;
        end
    end

endmodule
