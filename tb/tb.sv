`timescale 1ns/1ps

module tb;

  import uvm_pkg::*;
  import systolic_array_2x2_pkg::*;

  logic clk;

  systolic_array_2x2_if sif(clk);

  // 100 MHz clock: 10 ns period.
  initial clk = 1'b0;
  always #5 clk = ~clk;

  systolic_array_2x2 dut (
    .clk(clk),
    .rst(sif.rst),
    .start(sif.start),

    .a00(sif.a00), .a01(sif.a01),
    .a10(sif.a10), .a11(sif.a11),

    .b00(sif.b00), .b01(sif.b01),
    .b10(sif.b10), .b11(sif.b11),

    .busy(sif.busy),
    .done(sif.done),

    .c00(sif.c00), .c01(sif.c01),
    .c10(sif.c10), .c11(sif.c11)
  );

  // Independent assertion checker.
  systolic_array_2x2_assertions sva_checker (
    .clk(clk),
    .rst(sif.rst),
    .start(sif.start),
    .busy(sif.busy),
    .done(sif.done),

    .c00(sif.c00), .c01(sif.c01),
    .c10(sif.c10), .c11(sif.c11)
  );

  initial begin
    sif.rst = 1'b1;
    sif.start = 1'b0;

    sif.a00 = 0; sif.a01 = 0;
    sif.a10 = 0; sif.a11 = 0;

    sif.b00 = 0; sif.b01 = 0;
    sif.b10 = 0; sif.b11 = 0;

    uvm_config_db#(virtual systolic_array_2x2_if)::set(
      null, "*", "vif", sif
    );

    run_test("systolic_array_2x2_test");
  end

  initial begin
    repeat (3) @(negedge clk);
    sif.rst = 1'b0;
  end

  initial begin
    $dumpfile("../logs/systolic_array_2x2_batch1.vcd");
    $dumpvars(0, tb);
  end

endmodule
