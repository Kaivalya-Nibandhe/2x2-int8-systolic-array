
`timescale 1ns/1ps

module systolic_pe (
    input  logic clk,
    input  logic rst,
    input  logic enable,
    input  logic clear_acc,

    input  logic valid_in,

    input  logic signed [7:0] a_in,
    input  logic signed [7:0] b_in,

    output logic signed [7:0] a_out,
    output logic signed [7:0] b_out,

    output logic valid_out,

    output logic signed [31:0] acc_out
);

    // Signed multiplication result
    logic signed [15:0] product;

    // Optimized 17-bit internal accumulator
    logic signed [16:0] acc_internal;

    // Combinational multiplier
    assign product = a_in * b_in;

    // Sign-extend internal accumulator to 32-bit output
    assign acc_out = {{15{acc_internal[16]}}, acc_internal};

    // Sequential PE operation
    always_ff @(posedge clk) begin

        if (rst) begin

            a_out        <= 8'sd0;
            b_out        <= 8'sd0;
            valid_out    <= 1'b0;
            acc_internal <= 17'sd0;

        end

        else if (clear_acc) begin

            acc_internal <= 17'sd0;
            valid_out    <= 1'b0;

        end

        else if (enable) begin

            // Forward operands
            a_out <= a_in;
            b_out <= b_in;

            // Propagate valid signal
            valid_out <= valid_in;

            // Multiply and accumulate
            if (valid_in) begin

                acc_internal <= acc_internal +
                    {{1{product[15]}}, product};

            end

        end

        else begin

            // Prevent stale valid signals
            valid_out <= 1'b0;

        end

    end

endmodule

