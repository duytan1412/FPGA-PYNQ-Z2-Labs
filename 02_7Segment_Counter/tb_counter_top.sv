`timescale 1ns / 1ps

module tb_counter_top;
    localparam integer STEP = 12, HOLD = 2;     // all four digits shown in every count

    logic clk = 0, reset_btn = 1;
    logic [6:0] segment;
    logic [3:0] digit;
    logic [15:0] shown;
    integer checks = 0;

    always #4 clk = ~clk;                       // 125 MHz

    counter_top #(.STEP(STEP), .HOLD(HOLD)) dut (.*);
    seg7_reader reader (.clk, .reset(dut.reset), .segment, .digit, .shown);

    function automatic logic [15:0] to_bcd(input integer n);
        return {4'(n / 1000 % 10), 4'(n / 100 % 10), 4'(n / 10 % 10), 4'(n % 10)};
    endfunction

    task automatic check(input logic ok, input string what);
        if (ok !== 1'b1) $fatal(1, "FAIL %s, shown=%h", what, shown);
        checks++;
    endtask

    initial begin
        #2_000_000 $fatal(1, "FAIL timeout");
    end

    initial begin
        repeat (4) @(negedge clk);
        reset_btn = 0;
        @(posedge dut.step);
        for (int n = 1; n <= 10_001; n++) begin // through 9999 and back to 0001
            repeat (STEP) @(negedge clk);
            check(shown === to_bcd(n), $sformatf("display shows %0d", n % 10_000));
        end
        $display("PASS checks=%0d", checks);
        $finish;
    end
endmodule
