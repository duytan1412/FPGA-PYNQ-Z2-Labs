`timescale 1ns / 1ps

// Module: vending_machine
// Project: Smart Vending Machine FSM

module vending_machine(
    input        clk,           // System clock
    input        reset,         // Async reset (active high)
    input  [1:0] coin,          // Coin input: 01=5, 10=10, 11=20
    input  [1:0] item_sel,      // Item select: 01=A, 10=B, 11=C
    input        cancel,        // Cancel transaction
    output reg [7:0] balance,   // Current balance
    output reg [1:0] dispense,  // Item being dispensed
    output reg [7:0] change,    // Change to return
    output reg       error,     // Error flag (insufficient funds)
    output reg [2:0] state_out  // Current state (for debug)
);

    // State encoding (Moore FSM)
    localparam IDLE      = 3'b000;  // Waiting for coin
    localparam ACCUMULATE = 3'b001; // Accumulating coins
    localparam SELECT    = 3'b010;  // Processing item selection
    localparam DISPENSE  = 3'b011;  // Dispensing item
    localparam CHANGE    = 3'b100;  // Returning change
    localparam ERROR_ST  = 3'b101;  // Error state (insufficient funds)

    //=========================================================================
    // Coin Value Definition
    //=========================================================================
    localparam COIN_5    = 2'b01;   // 5 units
    localparam COIN_10   = 2'b10;   // 10 units
    localparam COIN_20   = 2'b11;   // 20 units

    // Products
    localparam ITEM_A    = 2'b01;   // Item A
    localparam ITEM_B    = 2'b10;   // Item B
    localparam ITEM_C    = 2'b11;   // Item C

    // Prices
    localparam PRICE_A   = 8'd15;   // Item A costs 15
    localparam PRICE_B   = 8'd25;   // Item B costs 25
    localparam PRICE_C   = 8'd30;   // Item C costs 30
    localparam MAX_BALANCE = 8'd99; // Overflow protection

    // Internals
    reg [2:0] state, next_state;    // Current and next state
    reg [7:0] item_price;           // Selected item price
    reg [1:0] selected_item;        // Selected item ID

    // Coin inputs
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Next state logic
    always @(*) begin
        next_state = state;  // Default: stay in current state
        
        case (state)
            IDLE: begin
                if (cancel)
                    next_state = CHANGE;
                else if (coin != 2'b00)
                    next_state = ACCUMULATE;
            end
            
            ACCUMULATE: begin
                if (cancel)                    // Priority handle for cancel
                    next_state = CHANGE;
                else if (item_sel != 2'b00)
                    next_state = SELECT;
                // Stay in ACCUMULATE until action or cancel
            end
            
            SELECT: begin
                if (balance >= item_price)
                    next_state = DISPENSE;
                else
                    next_state = ERROR_ST;
            end
            
            DISPENSE: begin
                next_state = CHANGE;
            end
            
            CHANGE: begin
                next_state = IDLE;
            end
            
            ERROR_ST: begin
                next_state = IDLE;
            end
            
            default: next_state = IDLE;
        endcase
    end

    // Output logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset all outputs
            balance <= 8'd0;
            dispense <= 2'b00;
            change <= 8'd0;
            error <= 1'b0;
            item_price <= 8'd0;
            selected_item <= 2'b00;
            state_out <= IDLE;
        end else begin
            state_out <= state;  // Debug output
            
            case (state)
                IDLE: begin
                    dispense <= 2'b00;
                    change <= 8'd0;
                    error <= 1'b0;
                    
                    // Add coins
                    if (coin != 2'b00 && !cancel) begin
                        case (coin)
                            COIN_5:  if (balance + 8'd5 <= MAX_BALANCE) balance <= balance + 8'd5;
                            COIN_10: if (balance + 8'd10 <= MAX_BALANCE) balance <= balance + 8'd10;
                            COIN_20: if (balance + 8'd20 <= MAX_BALANCE) balance <= balance + 8'd20;
                        endcase
                    end
                end
                
                ACCUMULATE: begin
                    // Add more coins
                    if (coin != 2'b00 && !cancel) begin
                        case (coin)
                            COIN_5:  if (balance + 8'd5 <= MAX_BALANCE) balance <= balance + 8'd5;
                            COIN_10: if (balance + 8'd10 <= MAX_BALANCE) balance <= balance + 8'd10;
                            COIN_20: if (balance + 8'd20 <= MAX_BALANCE) balance <= balance + 8'd20;
                        endcase
                    end
                    
                    // Store selected item and price
                    if (item_sel != 2'b00 && !cancel) begin
                        selected_item <= item_sel;
                        case (item_sel)
                            ITEM_A: item_price <= PRICE_A;
                            ITEM_B: item_price <= PRICE_B;
                            ITEM_C: item_price <= PRICE_C;
                            default: item_price <= 8'd0;
                        endcase
                    end
                end
                
                SELECT: begin
                    // Decision made in next_state logic
                end
                
                DISPENSE: begin
                    dispense <= selected_item;
                    balance <= balance - item_price;  // Subtract price (ALU)
                end
                
                CHANGE: begin
                    change <= balance;    // Return all balance as change
                    balance <= 8'd0;      // Clear balance
                    dispense <= 2'b00;    // Clear dispense
                end
                
                ERROR_ST: begin
                    error <= 1'b1;        // Set error flag
                    dispense <= 2'b00;    // No dispense
                end
            endcase
        end
    end

endmodule
