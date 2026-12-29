`timescale 1ns / 1ps

// Vending machine controller: six-state FSM with registered outputs.
// Coins of 5, 10 and 20. Item A costs 15, B costs 25, C costs 30.
module vending_machine(
    input  wire       clk,
    input  wire       reset,        // asynchronous, active high
    input  wire [1:0] coin,         // one-clock pulse: 01 = 5, 10 = 10, 11 = 20
    input  wire [1:0] item_sel,     // one-clock pulse: 01 = A, 10 = B, 11 = C
    input  wire       cancel,       // one-clock pulse: refund the balance
    output reg  [7:0] balance,
    output reg  [1:0] dispense,     // item code, high for one clock per sale
    output reg  [7:0] change,       // money returned, high for one clock
    output reg        error         // balance too low for the item, one clock
);

    localparam [2:0] IDLE       = 3'd0,     // no credit
                     ACCUMULATE = 3'd1,     // has credit, takes coins and selections
                     SELECT     = 3'd2,     // compares balance with the price
                     DISPENSE   = 3'd3,
                     CHANGE     = 3'd4,     // returns what is left
                     ERROR_ST   = 3'd5;     // balance too low

    localparam [7:0] MAX_BALANCE = 8'd99;

    reg [2:0] state, next_state;
    reg [1:0] item;                         // selected item
    reg [7:0] price;                        // and its price

    function [7:0] coin_value;
        input [1:0] code;
        case (code)
            2'b01:   coin_value = 8'd5;
            2'b10:   coin_value = 8'd10;
            2'b11:   coin_value = 8'd20;
            default: coin_value = 8'd0;
        endcase
    endfunction

    function [7:0] item_price;
        input [1:0] code;
        case (code)
            2'b01:   item_price = 8'd15;
            2'b10:   item_price = 8'd25;
            2'b11:   item_price = 8'd30;
            default: item_price = 8'd0;
        endcase
    endfunction

    // A coin is taken only if it fits, and never in the same clock as a cancel.
    wire [7:0] new_balance = balance + coin_value(coin);
    wire       take_coin   = !cancel && new_balance <= MAX_BALANCE;

    always @(*) begin
        next_state = state;
        case (state)
            IDLE:       if (cancel)                 next_state = CHANGE;
                        else if (coin != 2'b00)     next_state = ACCUMULATE;
            ACCUMULATE: if (cancel)                 next_state = CHANGE;
                        else if (item_sel != 2'b00) next_state = SELECT;
            SELECT:     if (balance >= price)       next_state = DISPENSE;
                        else                        next_state = ERROR_ST;
            DISPENSE:   next_state = CHANGE;
            CHANGE:     next_state = IDLE;
            ERROR_ST:   next_state = ACCUMULATE;    // the credit is still there
            default:    next_state = IDLE;
        endcase
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state    <= IDLE;
            balance  <= 8'd0;
            dispense <= 2'b00;
            change   <= 8'd0;
            error    <= 1'b0;
            item     <= 2'b00;
            price    <= 8'd0;
        end else begin
            state    <= next_state;
            dispense <= 2'b00;
            change   <= 8'd0;
            error    <= 1'b0;

            case (state)
                IDLE, ACCUMULATE: begin
                    if (take_coin)
                        balance <= new_balance;
                    if (state == ACCUMULATE) begin
                        item  <= item_sel;
                        price <= item_price(item_sel);
                    end
                end
                DISPENSE: begin
                    dispense <= item;
                    balance  <= balance - price;
                end
                CHANGE: begin
                    change  <= balance;
                    balance <= 8'd0;
                end
                ERROR_ST:
                    error <= 1'b1;
                default: ;
            endcase
        end
    end

endmodule
