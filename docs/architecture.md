# Architecture Documentation

## 1. Overview

The design implements a 2x2 systolic array containing four
processing elements.

## 2. Processing Element

Each PE receives two signed 8-bit operands.

The multiplication operation is:

    product = a_in * b_in

The product is signed 16-bit.

When valid_in is asserted and the PE is enabled:

    accumulator = accumulator + product

The internal accumulator is signed 17-bit and is sign-extended
to the 32-bit output port.

Each PE also registers and forwards its input operands.

## 3. Array Organization

    PE00 ---> PE01
      |         |
      v         v
    PE10 ---> PE11

The array connects the forwarding outputs of neighboring PEs.

## 4. Controller

The top-level controller:
- Captures input matrix elements when start is accepted.
- Asserts busy during computation.
- Schedules operands and valid signals.
- Advances the internal cycle counter.
- Pulses done when the scheduled operation completes.

## 5. Reset and Accumulator Clear

The design uses an active-high synchronous reset.

A new accepted operation generates the accumulator-clear
control signal for the processing elements.

## 6. Design Scope

This repository contains the 2x2 implementation.

The internal accumulator is 17-bit, despite the 32-bit output
ports. The 32-bit output is a sign-extended representation.
