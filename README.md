# 2x2 INT8 Systolic Array Accelerator

A SystemVerilog-based 2x2 systolic array accelerator for signed INT8
matrix multiplication, with a UVM-style verification environment.

The project demonstrates RTL design, multiply-accumulate processing
elements, operand forwarding, functional coverage, assertions,
scoreboard-based checking and seeded regression testing.

## Project Overview

The architecture consists of four Processing Elements (PEs) arranged
in a 2x2 systolic configuration.

Each PE performs signed multiplication and accumulation while
forwarding operands to neighboring processing elements.

### Design Specifications

| Parameter | Specification |
|---|---|
| Architecture | 2x2 Systolic Array |
| Input data | Signed INT8 |
| Multiplication | Signed 8x8 |
| Product width | 16 bits |
| Internal PE accumulator | Signed 17 bits |
| Accumulator output | Signed 32-bit sign-extended |
| Clock | Synchronous |
| Reset | Active-high synchronous |
| Control signals | start, busy, done |
| RTL language | SystemVerilog |

## Architecture

```text
             PE00 ------> PE01
               |            |
               v            v
             PE10 ------> PE11
```

Each processing element contains:
- Signed multiplier
- Accumulator
- Operand forwarding registers
- Valid signal propagation

The top-level module handles matrix input capture, operand scheduling,
valid signal generation and operation control.

## Repository Structure

```text
2x2-int8-systolic-array/
|
|-- rtl/
|   |-- systolic_array_2x2.sv
|   |-- systolic_pe.sv
|
|-- tb/
|   |-- systolic_array_2x2_if.sv
|   |-- systolic_array_2x2_pkg.sv
|   |-- systolic_array_2x2_item.svh
|   |-- systolic_array_2x2_sequence.svh
|   |-- systolic_array_2x2_random_sequence.svh
|   |-- systolic_array_2x2_corner_sequence.svh
|   |-- systolic_array_2x2_sequencer.svh
|   |-- systolic_array_2x2_driver.svh
|   |-- systolic_array_2x2_monitor.svh
|   |-- systolic_array_2x2_agent.svh
|   |-- systolic_array_2x2_scoreboard.svh
|   |-- systolic_array_2x2_coverage.svh
|   |-- systolic_array_2x2_env.svh
|   |-- systolic_array_2x2_test.svh
|   |-- systolic_array_2x2_assertions.sv
|   |-- tb.sv
|
|-- sim/
|   |-- Makefile
|   |-- regression.sh
|
|-- scripts/
|   |-- check_env.sh
|
|-- docs/
|   |-- architecture.md
|   |-- verification.md
|   |-- results.md
|   |-- final_verification_results.txt
|
|-- logs/
|   |-- regression_seed_101.log
|   |-- regression_seed_202.log
|   |-- regression_seed_303.log
|   |-- regression_seed_404.log
|   |-- regression_seed_505.log
|
|-- .gitignore
|-- LICENSE
|-- README.md
```

## Verification Environment

The verification environment uses a UVM-style architecture.

Components include:
- Interface and transaction class
- Sequence and sequencer
- Driver and monitor
- Agent and environment
- Scoreboard
- Functional coverage collector
- Directed, random and corner-case sequences
- SystemVerilog assertions

### Verification Results

| Verification Metric | Result |
|---|---:|
| Scoreboard transactions | 18/18 PASS |
| Functional coverage | 40/40 bins (100%) |
| Regression seeds | 5/5 PASS |
| UVM errors | 0 |
| UVM fatals | 0 |
| Assertion failures | 0 |

Control checks include:
- Synchronous reset while idle
- Start pulse while busy
- Reset during an operation
- Successful operation after reset

The reported results cover the tested simulation scenarios and
do not represent exhaustive formal verification.

## Tools and Technologies

- SystemVerilog
- Verilator 5.052
- UVM source (`uvm-core`)
- Linux / Ubuntu
- Make
- Bash scripting
- Git and GitHub

## Running the Simulation

### Prerequisites

Install Verilator and Make. Obtain the UVM source separately and
place it at:

`$HOME/uvm-core`

The expected UVM package path is:

`$HOME/uvm-core/src/uvm_pkg.sv`

### Run a single simulation

```bash
cd sim
make check
make run
```

### Run the five-seed regression

```bash
cd sim
./regression.sh
```

The regression uses seeds:

`101, 202, 303, 404, 505`

Each run checks the expected scoreboard result and functional
coverage summary.

### Clean generated build files

```bash
cd sim
make clean
```

The clean target should preserve previously generated regression logs.

## Results

Selected regression logs are available in the `logs/` directory.
Additional verification details are documented under `docs/`.

## Future Improvements

- Parameterize the architecture for larger systolic arrays.
- Develop an 8x8 INT8 systolic array.
- Extend accumulator overflow handling and status reporting.
- Explore RTL optimization and PPA improvements.
- Complete synthesis-to-GDSII implementation for larger designs.

## Author

Developed as an academic RTL design and design verification project.

## License

Released under the MIT License.

## Simulation Waveform

The waveform below was generated using the project's
SystemVerilog RTL and UVM-style verification environment
with Verilator tracing enabled.

It illustrates:

- Input matrix values
- PE valid signals
- Accumulator outputs
- Clock and reset behavior
- Start, busy and done control signals
- Computation cycle progression

![2x2 Systolic Array Simulation Waveform](docs/images/simulation_waveform.png)
