`timescale 1ns / 1ps

// Four hex digits on a multiplexed 7-segment display.
// One digit is on at a time. Segments and digit selects are active low.
module seg7_mux #(
    parameter integer HOLD = 125_000            // 1 ms per digit at 125 MHz
)(
    input  wire        clk,
    input  wire        reset,
    input  wire [15:0] value,                   // value[3:0] is the rightmost digit
    output reg  [6:0]  segment,                 // {g, f, e, d, c, b, a}
    output reg  [3:0]  digit                    // digit[0] is the rightmost digit
);

    wire       next;
    reg  [1:0] index;
    wire [3:0] nibble = value[4*index +: 4];

    tick_gen #(.PERIOD(HOLD)) hold (.clk(clk), .reset(reset), .tick(next));

    always @(posedge clk or posedge reset) begin
        if (reset)
            index <= 2'd0;
        else if (next)
            index <= index + 1'b1;
    end

    // Both outputs are registered on the same edge, so a digit never shows
    // the segments of its neighbour.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            segment <= 7'b1111111;
            digit   <= 4'b1111;
        end else begin
            digit <= ~(4'b0001 << index);
            case (nibble)
                4'h0: segment <= 7'b1000000;
                4'h1: segment <= 7'b1111001;
                4'h2: segment <= 7'b0100100;
                4'h3: segment <= 7'b0110000;
                4'h4: segment <= 7'b0011001;
                4'h5: segment <= 7'b0010010;
                4'h6: segment <= 7'b0000010;
                4'h7: segment <= 7'b1111000;
                4'h8: segment <= 7'b0000000;
                4'h9: segment <= 7'b0010000;
                4'hA: segment <= 7'b0001000;
                4'hB: segment <= 7'b0000011;
                4'hC: segment <= 7'b1000110;
                4'hD: segment <= 7'b0100001;
                4'hE: segment <= 7'b0000110;
                4'hF: segment <= 7'b0001110;
            endcase
        end
    end

endmodule
