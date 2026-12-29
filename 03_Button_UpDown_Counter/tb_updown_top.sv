`timescale 1ns / 1ps

module tb_updown_top;
    localparam integer STABLE = 8, HOLD = 2;

    logic clk = 0, reset_btn = 1, up_btn = 0, down_btn = 0;
    logic [6:0] segment;
    logic [3:0] digit, expected = 0;
    logic [15:0] shown;
    integer checks = 0;

    always #4 clk = ~clk;                       // 125 MHz

    updown_top #(.STABLE(STABLE), .HOLD(HOLD)) dut (.*);
    seg7_reader reader (.clk, .reset(dut.reset), .segment, .digit, .shown);

    task automatic check(input string what);
        repeat (12) @(negedge clk);             // one full display refresh
        if (shown !== {12'h000, expected})
            $fatal(1, "FAIL %s, expected=%h shown=%h", what, expected, shown);
        checks++;
    endtask

    // Contacts bounce for a few nanoseconds that are not aligned to the clock.
    task automatic bounce(input logic [1:0] pressed);
        repeat (5) begin
            {up_btn, down_btn} = pressed;
            #(1 + $urandom_range(0, 20));
            {up_btn, down_btn} = 2'b00;
            #(1 + $urandom_range(0, 20));
        end
    endtask

    task automatic press(input logic [1:0] buttons, input integer clocks);
        bounce(buttons);
        {up_btn, down_btn} = buttons;
        repeat (clocks) @(negedge clk);
        bounce(buttons);
        repeat (2 * STABLE) @(negedge clk);
    endtask

    initial begin
        #200_000 $fatal(1, "FAIL timeout");
    end

    initial begin
        repeat (4) @(negedge clk);
        reset_btn = 0;
        check("zero after reset");
        repeat (17) begin
            press(2'b10, 2 * STABLE);
            expected++;
            check("one press up is one count, F wraps to 0");
        end
        repeat (3) begin
            press(2'b01, 2 * STABLE);
            expected--;
            check("one press down is one count, 0 wraps to F");
        end
        press(2'b10, 20 * STABLE);
        expected++;
        check("a held button counts once");
        bounce(2'b10);
        repeat (2 * STABLE) @(negedge clk);
        check("a glitch shorter than STABLE is ignored");
        $display("PASS checks=%0d", checks);
        $finish;
    end
endmodule
