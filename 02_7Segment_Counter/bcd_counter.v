`timescale 1ns / 1ps

// Four decimal digits, 0000 to 9999, one count per enable.
module bcd_counter(
    input  wire        clk,
    input  wire        reset,
    input  wire        enable,
    output reg  [15:0] value                    // {thousands, hundreds, tens, ones}
);

    // A digit moves when every digit to its right is 9.
    wire tens_en      = enable      && value[3:0]  == 4'd9;
    wire hundreds_en  = tens_en     && value[7:4]  == 4'd9;
    wire thousands_en = hundreds_en && value[11:8] == 4'd9;

    function [3:0] next_digit;
        input [3:0] d;
        next_digit = (d == 4'd9) ? 4'd0 : d + 4'd1;
    endfunction

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            value <= 16'h0000;
        end else begin
            if (enable)       value[3:0]   <= next_digit(value[3:0]);
            if (tens_en)      value[7:4]   <= next_digit(value[7:4]);
            if (hundreds_en)  value[11:8]  <= next_digit(value[11:8]);
            if (thousands_en) value[15:12] <= next_digit(value[15:12]);
        end
    end

endmodule
