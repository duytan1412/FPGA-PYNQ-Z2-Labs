`timescale 1ns / 1ps

module tb_led_blink;
    localparam integer STEP = 5;

    logic clk = 0, reset_btn = 1;
    logic [3:0] led, expected;
    integer checks = 0;

    always #4 clk = ~clk;                       // 125 MHz

    led_blink #(.STEP(STEP)) dut (.*);

    task automatic check(input logic ok, input string what);
        if (ok !== 1'b1) $fatal(1, "FAIL %s, led=%b", what, led);
        checks++;
    endtask

    initial begin
        #20000 $fatal(1, "FAIL timeout");
    end

    initial begin
        repeat (4) @(negedge clk);
        check(led === 4'b0001, "reset pattern");
        reset_btn = 0;
        while (led === 4'b0001) @(negedge clk); // first step after reset
        expected = 4'b0010;
        repeat (12) begin                       // three full turns
            repeat (STEP) begin
                check(led === expected, "each LED stays on for STEP clocks");
                @(negedge clk);
            end
            expected = {expected[2:0], expected[3]};
        end
        #1 reset_btn = 1;                       // between clock edges
        #1 check(led === 4'b0001, "reset works without a clock edge");
        $display("PASS checks=%0d", checks);
        $finish;
    end
endmodule
