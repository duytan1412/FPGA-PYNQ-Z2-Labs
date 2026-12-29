`timescale 1ns / 1ps

// Push button to one clean pulse per press.
//   1. Two flops bring the asynchronous button into the clock domain.
//   2. A new level counts only after it stays the same for STABLE clocks.
//   3. `pressed` is high for one clock on each accepted press.
module debounce #(
    parameter integer STABLE = 2_500_000        // 20 ms at 125 MHz
)(
    input  wire clk,
    input  wire reset,
    input  wire button,
    output reg  pressed
);

    localparam integer WIDTH = $clog2(STABLE);
    localparam [WIDTH-1:0] LAST = STABLE[WIDTH-1:0] - 1'b1;

    (* ASYNC_REG = "TRUE" *) reg [1:0] sync;
    reg             level;
    reg [WIDTH-1:0] count;

    always @(posedge clk)
        sync <= {sync[0], button};

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            count   <= 0;
            level   <= 1'b0;
            pressed <= 1'b0;
        end else begin
            pressed <= 1'b0;
            if (sync[1] == level) begin
                count <= 0;                     // no change, or it bounced back
            end else if (count == LAST) begin
                count   <= 0;
                level   <= sync[1];
                pressed <= sync[1];             // press only, not release
            end else begin
                count <= count + 1'b1;
            end
        end
    end

endmodule
