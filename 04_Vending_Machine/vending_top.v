`timescale 1ns / 1ps

// Vending machine on the PYNQ-Z2.
//   SW1:SW0   code: 01, 10 or 11
//   BTN1      insert the coin with that code (5, 10, 20)
//   BTN2      buy the item with that code (A, B, C)
//   BTN3      cancel
//   display   left two digits: last change, right two digits: balance
//   LD1:LD0   last item sold      LD2  has credit      LD3  balance too low
module vending_top #(
    parameter integer STABLE = 2_500_000,       // 20 ms debounce at 125 MHz
    parameter integer HOLD   = 125_000          // 1 ms per display digit
)(
    input  wire       clk,
    input  wire       reset_btn,
    input  wire       coin_btn,
    input  wire       item_btn,
    input  wire       cancel_btn,
    input  wire [1:0] code_sw,
    output wire [3:0] led,
    output wire [6:0] segment,
    output wire [3:0] digit
);

    wire reset, coin_in, item_in, cancel;

    reset_sync                  sync      (.clk(clk), .reset_btn(reset_btn), .reset(reset));
    debounce #(.STABLE(STABLE)) coin_db   (.clk(clk), .reset(reset), .button(coin_btn),   .pressed(coin_in));
    debounce #(.STABLE(STABLE)) item_db   (.clk(clk), .reset(reset), .button(item_btn),   .pressed(item_in));
    debounce #(.STABLE(STABLE)) cancel_db (.clk(clk), .reset(reset), .button(cancel_btn), .pressed(cancel));

    // The switches are set long before a button is pressed, so two flops are enough.
    (* ASYNC_REG = "TRUE" *) reg [1:0] code_meta, code;
    always @(posedge clk) begin
        code_meta <= code_sw;
        code      <= code_meta;
    end

    wire [7:0] balance, change;
    wire [1:0] dispense;
    wire       error;

    vending_machine machine (
        .clk(clk), .reset(reset),
        .coin    (coin_in ? code : 2'b00),
        .item_sel(item_in ? code : 2'b00),
        .cancel(cancel),
        .balance(balance), .dispense(dispense), .change(change), .error(error)
    );

    // Results last one clock: hold them until the next button press.
    reg [7:0] last_change;
    reg [1:0] last_item;
    reg       last_error;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            last_change <= 8'd0;
            last_item   <= 2'b00;
            last_error  <= 1'b0;
        end else if (coin_in || item_in || cancel) begin
            last_change <= 8'd0;
            last_item   <= 2'b00;
            last_error  <= 1'b0;
        end else begin
            if (change != 8'd0)    last_change <= change;
            if (dispense != 2'b00) last_item   <= dispense;
            if (error)             last_error  <= 1'b1;
        end
    end

    assign led = {last_error, balance != 8'd0, last_item};

    // Binary 0 to 99 to two decimal digits: add 6 for every full ten, so 35 becomes 8'h35.
    function [7:0] to_bcd;
        input [7:0] n;
        to_bcd = n + 8'd6 * (n / 8'd10);
    endfunction

    reg [15:0] shown;
    always @(posedge clk or posedge reset) begin
        if (reset) shown <= 16'h0000;
        else       shown <= {to_bcd(last_change), to_bcd(balance)};
    end

    seg7_mux #(.HOLD(HOLD)) display (.clk(clk), .reset(reset), .value(shown),
                                     .segment(segment), .digit(digit));

endmodule
