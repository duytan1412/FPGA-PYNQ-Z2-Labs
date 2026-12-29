`timescale 1ns / 1ps

// 4-bit counter driven by two push buttons, shown in hex on the display.
// One press is one count, however long the button is held.
module updown_top #(
    parameter integer STABLE = 2_500_000,       // 20 ms debounce at 125 MHz
    parameter integer HOLD   = 125_000          // 1 ms per display digit
)(
    input  wire       clk,
    input  wire       reset_btn,
    input  wire       up_btn,
    input  wire       down_btn,
    output wire [6:0] segment,
    output wire [3:0] digit
);

    wire      reset, up, down;
    reg [3:0] count;

    reset_sync                  sync   (.clk(clk), .reset_btn(reset_btn), .reset(reset));
    debounce #(.STABLE(STABLE)) up_in  (.clk(clk), .reset(reset), .button(up_btn),   .pressed(up));
    debounce #(.STABLE(STABLE)) dn_in  (.clk(clk), .reset(reset), .button(down_btn), .pressed(down));

    always @(posedge clk or posedge reset) begin
        if (reset)
            count <= 4'd0;
        else if (up && !down)
            count <= count + 1'b1;              // wraps F to 0
        else if (down && !up)
            count <= count - 1'b1;              // wraps 0 to F
    end

    seg7_mux #(.HOLD(HOLD)) display (.clk(clk), .reset(reset), .value({12'h000, count}),
                                     .segment(segment), .digit(digit));

endmodule
