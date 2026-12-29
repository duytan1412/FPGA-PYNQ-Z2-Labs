`timescale 1ns / 1ps

// Ten scenarios. The money in must always equal the money out:
// price of what was sold + change returned + balance still held.
module tb_vending_machine;
    logic clk = 0, reset = 0, cancel = 0, error;
    logic [1:0] coin = 0, item_sel = 0, dispense;
    logic [7:0] balance, change;

    integer checks = 0, scenarios = 0;
    integer credit = 0;                         // reference model of the balance
    integer sales = 0, returned = 0, errors = 0;
    logic [1:0] last_item = 0;

    always #5 clk = ~clk;

    vending_machine dut (.*);

    task automatic check(input logic ok, input string what);
        if (ok !== 1'b1)
            $fatal(1, "FAIL %s: balance=%0d sales=%0d returned=%0d errors=%0d",
                   what, balance, sales, returned, errors);
        checks++;
    endtask

    always @(negedge clk) if (!reset) begin
        if (dispense != 0) begin
            sales++;
            last_item = dispense;
        end
        returned += change;
        errors   += error;
        check(balance <= 99, "balance never passes 99");
    end

    task automatic start(input string name);
        #1 reset = 1;                           // away from the clock edge
        #1 check(balance === 0 && dispense === 0 && change === 0 && error === 0,
                 "reset clears everything without a clock edge");
        repeat (2) @(negedge clk);
        credit = 0;  sales = 0;  returned = 0;  errors = 0;
        reset = 0;
        scenarios++;
        $display("%2d  %s", scenarios, name);
    endtask

    task automatic insert(input logic [1:0] code, input integer value);
        @(negedge clk) coin = code;
        @(negedge clk) coin = 0;
        if (credit + value <= 99) credit += value;
        check(balance === credit, "coin counted once");
    endtask

    task automatic select(input logic [1:0] code);
        @(negedge clk) item_sel = code;
        @(negedge clk) item_sel = 0;
        repeat (6) @(negedge clk);
    endtask

    task automatic refund(input logic [1:0] coin_in_same_clock);
        @(negedge clk) begin cancel = 1; coin = coin_in_same_clock; end
        @(negedge clk) begin cancel = 0; coin = 0; end
        repeat (4) @(negedge clk);
        check(returned == credit && balance === 0 && sales == 0, "cancel refunds the balance");
    endtask

    initial begin
        #20_000 $fatal(1, "FAIL timeout");
    end

    initial begin
        for (int item = 1; item <= 3; item++) begin
            start($sformatf("30 in, buy item %0d", item));
            insert(3, 20);
            insert(2, 10);
            select(item[1:0]);
            check(sales == 1 && last_item === item[1:0], "exactly one item, the right one");
            check(returned == (item == 1 ? 15 : item == 2 ? 5 : 0), "right change");
            check(balance === 0 && errors == 0, "sale finished");
        end

        start("cancel with a balance");
        insert(1, 5);
        insert(2, 10);
        refund(0);

        start("cancel and a 20 coin in the same clock, balance 5");
        insert(1, 5);
        refund(3);

        start("cancel and a 20 coin in the same clock, no balance");
        refund(3);

        start("balance too low, then refund");
        insert(2, 10);
        select(1);
        check(errors == 1 && sales == 0 && balance === 10, "error keeps the money");
        refund(0);

        start("balance too low for C, then buy A without another coin");
        insert(3, 20);
        select(3);
        check(errors == 1 && sales == 0 && balance === 20, "error keeps the money");
        select(1);
        check(sales == 1 && last_item === 1 && returned == 5, "credit can still be spent after an error");

        start("fifth 20 coin does not fit under 99");
        repeat (5) insert(3, 20);
        check(balance === 80, "coin rejected, not clipped");
        refund(0);

        start("selection with no balance, then reset with a balance");
        select(2);
        check(sales == 0 && errors == 0 && balance === 0, "ignored");
        insert(3, 20);
        #1 reset = 1;
        #1 check(balance === 0 && returned == 0, "reset clears the balance and pays nothing");

        $display("PASS scenarios=%0d checks=%0d", scenarios, checks);
        $finish;
    end
endmodule
