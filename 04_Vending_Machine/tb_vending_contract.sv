`timescale 1ns/1ps
module tb_vending_contract;
    logic clk = 0;
    always #5 clk = ~clk;
    logic reset = 1;
    logic [1:0] coin = 0, item_sel = 0, dispense;
    logic cancel = 0, error;
    logic [7:0] balance, change;
    logic [2:0] state_out;
    integer checks = 0, cases = 0, dispensed_count = 0, refund_total = 0, errors_seen = 0;
    integer model_balance = 0;
    logic [1:0] last_dispense = 0;
    bit inject_read_fault;
    vending_machine dut (.*);
    task automatic require(input logic condition, input string reason);
        if (condition !== 1'b1) $fatal(1, "CHECK_FAILED %s", reason);
        checks++;
    endtask
    always @(negedge clk) begin
        if (!reset) begin
            if (dispense != 0) begin
                dispensed_count++;
                last_dispense = dispense;
            end
            if (change != 0) refund_total += change;
            if (error) errors_seen++;
            require(balance <= 99, "balance bound");
        end
    end
    task automatic reset_dut;
        @(posedge clk); #1;
        reset = 1;
        coin = 0;
        item_sel = 0;
        cancel = 0;
        repeat (3) @(posedge clk);
        #1;
        require(balance === 0 && dispense === 0 && change === 0 && error === 0, "asynchronous reset");
        dispensed_count = 0;
        refund_total = 0;
        errors_seen = 0;
        model_balance = 0;
        reset = 0;
    endtask
    task automatic insert_coin(input logic [1:0] code, input integer value);
        @(negedge clk); #1; coin = code;
        @(negedge clk); #1; coin = 0;
        if (model_balance + value <= 99) model_balance += value;
        require((balance ^ (inject_read_fault ? 8'h1 : 8'h0)) === model_balance, "coin balance");
    endtask
    task automatic choose(input logic [1:0] item);
        @(negedge clk); #1; item_sel = item;
        @(negedge clk); #1; item_sel = 0;
        repeat (6) @(negedge clk);
        #1;
    endtask
    task automatic refund(input logic [1:0] simultaneous_coin);
        @(negedge clk); #1; cancel = 1; coin = simultaneous_coin;
        @(negedge clk); #1; cancel = 0; coin = 0;
        repeat (4) @(negedge clk);
        #1;
        require(refund_total == model_balance && balance === 0 && dispensed_count == 0,
                $sformatf("cancel priority expected_refund=%0d actual=%0d", model_balance, refund_total));
    endtask
    initial begin
        #20000;
        $fatal(1, "TIMEOUT vending contract");
    end
    initial begin
        inject_read_fault = $test$plusargs("FAULT");
        reset_dut();
        refund(3);
        cases++;
        reset_dut();
        insert_coin(1, 5);
        refund(3);
        cases++;
        for (integer product = 1; product <= 3; product++) begin
            reset_dut();
            insert_coin(3, 20);
            insert_coin(2, 10);
            choose(product[1:0]);
            require(dispensed_count == 1 && last_dispense === product[1:0], "one correct product per purchase");
            require(refund_total == 30 - (product == 1 ? 15 : product == 2 ? 25 : 30), "purchase conservation");
            require(balance === 0 && errors_seen == 0, "purchase completed");
            cases++;
        end
        reset_dut();
        insert_coin(2, 10);
        choose(1);
        require(dispensed_count == 0 && refund_total == 0 && balance === 10 && errors_seen == 1, "insufficient funds preserve credit");
        refund(0);
        cases++;
        reset_dut();
        repeat (5) insert_coin(3, 20);
        require(balance === 80, "overflow coin rejected rather than clipped");
        refund(0);
        cases++;
        reset_dut();
        choose(2);
        require(balance === 0 && dispensed_count == 0 && errors_seen == 0, "empty selection ignored");
        cases++;
        reset_dut();
        insert_coin(3, 20);
        reset_dut();
        require(dispensed_count == 0 && refund_total == 0 && balance === 0, "mid-credit reset clears without payout");
        cases++;
        $display("VENDING_DEMO three_products conservation cancellation overflow reset");
        $display("BLOCK_PASS scenarios=%0d checks=%0d", cases, checks);
        $finish;
    end
endmodule
