`timescale 1ns / 1ps

// Reset button to clean reset: asserts at once, releases on a clock edge.
module reset_sync(
    input  wire clk,
    input  wire reset_btn,
    output wire reset
);

    (* ASYNC_REG = "TRUE" *) reg [1:0] ff;

    always @(posedge clk or posedge reset_btn) begin
        if (reset_btn)
            ff <= 2'b11;
        else
            ff <= {ff[0], 1'b0};
    end

    assign reset = ff[1];

endmodule
