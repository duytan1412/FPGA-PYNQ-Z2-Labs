`timescale 1ns / 1ps

// Simulation only: reads the multiplexed display the way a person would.
// Fails if two digits are on together or a pattern is not a hex digit.
module seg7_reader(
    input  logic        clk,
    input  logic        reset,
    input  logic [6:0]  segment,
    input  logic [3:0]  digit,
    output logic [15:0] shown                   // last value seen on each digit
);
    function automatic logic [4:0] decode(input logic [6:0] pattern);
        case (~pattern)                         // lit segments, {g, f, e, d, c, b, a}
            7'h3f: return 5'h00;  7'h06: return 5'h01;  7'h5b: return 5'h02;  7'h4f: return 5'h03;
            7'h66: return 5'h04;  7'h6d: return 5'h05;  7'h7d: return 5'h06;  7'h07: return 5'h07;
            7'h7f: return 5'h08;  7'h6f: return 5'h09;  7'h77: return 5'h0a;  7'h7c: return 5'h0b;
            7'h39: return 5'h0c;  7'h5e: return 5'h0d;  7'h79: return 5'h0e;  7'h71: return 5'h0f;
            default: return 5'h1f;
        endcase
    endfunction

    logic [3:0] lit;
    assign lit = ~digit;

    always @(negedge clk) begin
        if (reset) begin
            shown = 16'hxxxx;
        end else if (lit !== 4'b0000) begin
            if ($countones(lit) != 1) $fatal(1, "FAIL two digits on, digit=%b", digit);
            if (decode(segment) === 5'h1f) $fatal(1, "FAIL unknown pattern %b", segment);
            for (int i = 0; i < 4; i++)
                if (lit[i]) shown[4*i +: 4] = decode(segment);
        end
    end
endmodule
