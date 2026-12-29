`timescale 1ns / 1ps

// Uses the board the way a person does: switches, bouncing buttons, display.
module tb_vending_top;
    localparam integer STABLE = 8, HOLD = 2;

    logic clk = 0, reset_btn = 1, coin_btn = 0, item_btn = 0, cancel_btn = 0;
    logic [1:0] code_sw = 0;
    logic [3:0] led, digit;
    logic [6:0] segment;
    logic [15:0] shown;
    integer checks = 0;

    always #4 clk = ~clk;                       // 125 MHz

    vending_top #(.STABLE(STABLE), .HOLD(HOLD)) dut (.*);
    seg7_reader reader (.clk, .reset(dut.reset), .segment, .digit, .shown);

    // Contacts bounce for a few nanoseconds that are not aligned to the clock.
    task automatic bounce(input logic [2:0] buttons);
        repeat (5) begin
            {coin_btn, item_btn, cancel_btn} = buttons;
            #(1 + $urandom_range(0, 20));
            {coin_btn, item_btn, cancel_btn} = 3'b000;
            #(1 + $urandom_range(0, 20));
        end
    endtask

    task automatic press(input logic [2:0] buttons, input logic [1:0] code);
        code_sw = code;
        repeat (4) @(negedge clk);
        bounce(buttons);
        {coin_btn, item_btn, cancel_btn} = buttons;
        repeat (3 * STABLE) @(negedge clk);
        bounce(buttons);
        repeat (3 * STABLE) @(negedge clk);
    endtask

    task automatic see(input logic [15:0] display, input logic [3:0] leds, input string what);
        if (shown !== display || led !== leds)
            $fatal(1, "FAIL %s: display=%h led=%b, expected %h %b", what, shown, led, display, leds);
        checks++;
        $display("%2d  %s", checks, what);
    endtask

    initial begin
        #100_000 $fatal(1, "FAIL timeout");
    end

    initial begin
        repeat (4) @(negedge clk);
        reset_btn = 0;
        repeat (20) @(negedge clk);
        see(16'h00_00, 4'b0000, "display 00 00 after reset");
        press(3'b100, 2'b11);  see(16'h00_20, 4'b0100, "20 coin: balance 20");
        press(3'b010, 2'b11);  see(16'h00_20, 4'b1100, "item C costs 30: error LED, balance stays 20");
        press(3'b100, 2'b10);  see(16'h00_30, 4'b0100, "10 coin: balance 30, error LED off");
        press(3'b010, 2'b10);  see(16'h05_00, 4'b0010, "item B costs 25: item LED, change 05");
        press(3'b100, 2'b01);  see(16'h00_05, 4'b0100, "5 coin: change cleared, balance 5");
        press(3'b001, 2'b00);  see(16'h05_00, 4'b0000, "cancel: refund 05");
        $display("PASS checks=%0d", checks);
        $finish;
    end
endmodule
