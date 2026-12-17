
`timescale 1ns/1ps

module systolic_array_2x2 (
    input  logic clk,
    input  logic rst,
    input  logic start,

    input  logic signed [7:0] a00, a01,
    input  logic signed [7:0] a10, a11,

    input  logic signed [7:0] b00, b01,
    input  logic signed [7:0] b10, b11,

    output logic busy,
    output logic done,

    output logic signed [31:0] c00,
    output logic signed [31:0] c01,
    output logic signed [31:0] c10,
    output logic signed [31:0] c11
);

    // Controller
    logic [1:0] cycle_count;

    // Registered input matrices
    logic signed [7:0] a00_reg, a01_reg;
    logic signed [7:0] a10_reg, a11_reg;

    logic signed [7:0] b00_reg, b01_reg;
    logic signed [7:0] b10_reg, b11_reg;

    // PE input interconnections
    logic signed [7:0] a00_in, b00_in;
    logic signed [7:0] a01_in, b01_in;
    logic signed [7:0] a10_in, b10_in;
    logic signed [7:0] a11_in, b11_in;

    // Required PE forwarding outputs
    logic signed [7:0] a00_out, b00_out;
    logic signed [7:0] b01_out;
    logic signed [7:0] a10_out;

    // Valid input scheduling
    logic v00, v01, v10, v11;

    // Clear accumulators when a new operation starts
    wire clear_all = start && !busy;

    //==================================================
    // CONTROLLER
    //==================================================

    always_ff @(posedge clk) begin

        if (rst) begin

            busy        <= 1'b0;
            done        <= 1'b0;
            cycle_count <= 2'd0;

            a00_reg <= '0;
            a01_reg <= '0;
            a10_reg <= '0;
            a11_reg <= '0;

            b00_reg <= '0;
            b01_reg <= '0;
            b10_reg <= '0;
            b11_reg <= '0;

        end

        else begin

            done <= 1'b0;

            if (start && !busy) begin

                // Capture matrix A
                a00_reg <= a00;
                a01_reg <= a01;
                a10_reg <= a10;
                a11_reg <= a11;

                // Capture matrix B
                b00_reg <= b00;
                b01_reg <= b01;
                b10_reg <= b10;
                b11_reg <= b11;

                busy        <= 1'b1;
                cycle_count <= 2'd0;

            end

            else if (busy) begin

                if (cycle_count == 2'd3) begin

                    busy <= 1'b0;
                    done <= 1'b1;

                end

                else begin

                    cycle_count <= cycle_count + 1'b1;

                end

            end

        end

    end

    //==================================================
    // PE00 OPERAND SCHEDULING
    //==================================================

    assign a00_in =
        (cycle_count == 2'd0) ? a00_reg :
        (cycle_count == 2'd1) ? a01_reg :
        8'sd0;

    assign b00_in =
        (cycle_count == 2'd0) ? b00_reg :
        (cycle_count == 2'd1) ? b10_reg :
        8'sd0;

    //==================================================
    // PE01 OPERAND ROUTING
    //==================================================

    assign a01_in = a00_out;

    assign b01_in =
        (cycle_count == 2'd1) ? b01_reg :
        (cycle_count == 2'd2) ? b11_reg :
        8'sd0;

    //==================================================
    // PE10 OPERAND ROUTING
    //==================================================

    assign a10_in =
        (cycle_count == 2'd1) ? a10_reg :
        (cycle_count == 2'd2) ? a11_reg :
        8'sd0;

    assign b10_in = b00_out;

    //==================================================
    // PE11 OPERAND ROUTING
    //==================================================

    assign a11_in = a10_out;
    assign b11_in = b01_out;

    //==================================================
    // VALID SIGNAL SCHEDULING
    //==================================================

    assign v00 = busy && (cycle_count <= 2'd1);

    assign v01 = busy &&
                 (cycle_count >= 2'd1) &&
                 (cycle_count <= 2'd2);

    assign v10 = busy &&
                 (cycle_count >= 2'd1) &&
                 (cycle_count <= 2'd2);

    assign v11 = busy && cycle_count[1];

    //==================================================
    // PROCESSING ELEMENT INSTANTIATIONS
    //==================================================

    /* verilator lint_off PINCONNECTEMPTY */

    // PE00
    systolic_pe PE00 (
        .clk(clk),
        .rst(rst),
        .enable(busy),
        .clear_acc(clear_all),
        .valid_in(v00),
        .a_in(a00_in),
        .b_in(b00_in),
        .a_out(a00_out),
        .b_out(b00_out),
        .valid_out(),
        .acc_out(c00)
    );

    // PE01
    systolic_pe PE01 (
        .clk(clk),
        .rst(rst),
        .enable(busy),
        .clear_acc(clear_all),
        .valid_in(v01),
        .a_in(a01_in),
        .b_in(b01_in),
        .a_out(),
        .b_out(b01_out),
        .valid_out(),
        .acc_out(c01)
    );

    // PE10
    systolic_pe PE10 (
        .clk(clk),
        .rst(rst),
        .enable(busy),
        .clear_acc(clear_all),
        .valid_in(v10),
        .a_in(a10_in),
        .b_in(b10_in),
        .a_out(a10_out),
        .b_out(),
        .valid_out(),
        .acc_out(c10)
    );

    // PE11
    systolic_pe PE11 (
        .clk(clk),
        .rst(rst),
        .enable(busy),
        .clear_acc(clear_all),
        .valid_in(v11),
        .a_in(a11_in),
        .b_in(b11_in),
        .a_out(),
        .b_out(),
        .valid_out(),
        .acc_out(c11)
    );

    /* verilator lint_on PINCONNECTEMPTY */

endmodule

