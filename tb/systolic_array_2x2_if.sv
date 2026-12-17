`timescale 1ns/1ps

interface systolic_array_2x2_if(input logic clk);
  logic rst;
  logic start;

  logic signed [7:0] a00, a01, a10, a11;
  logic signed [7:0] b00, b01, b10, b11;

  logic busy;
  logic done;
  logic signed [31:0] c00, c01, c10, c11;

  // WHY: Clocking blocks document the intended testbench sampling/driving edge.
  // Driver/monitor use explicit negedge/posedge events initially for maximum
  // compatibility with Verilator's evolving virtual-interface clocking support.
  clocking drv_cb @(negedge clk);
    default input #1step output #1step;
    output start;
    output a00, a01, a10, a11;
    output b00, b01, b10, b11;
    input rst, busy, done;
    input c00, c01, c10, c11;
  endclocking

  clocking mon_cb @(negedge clk);
    default input #1step;
    input rst, start, busy, done;
    input a00, a01, a10, a11;
    input b00, b01, b10, b11;
    input c00, c01, c10, c11;
  endclocking

  // WHY: Modports make the DUT/testbench signal directions explicit.
  modport DUT (
    input clk, rst, start,
    input a00, a01, a10, a11,
    input b00, b01, b10, b11,
    output busy, done,
    output c00, c01, c10, c11
  );

  modport TB (clocking drv_cb, clocking mon_cb);
endinterface
