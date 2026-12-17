# Verification Methodology

## Environment

The project uses a UVM-style SystemVerilog verification environment
executed using Verilator and the external uvm-core source.

## Verification Components

- Interface
- Sequence item
- Sequence
- Random sequence
- Corner sequence
- Sequencer
- Driver
- Monitor
- Agent
- Scoreboard
- Functional coverage collector
- Environment
- Test
- Assertions

## Test Scenarios

The verification environment includes directed, corner-case and
seeded pseudo-random traffic.

Batch 4 additionally checks:

1. Synchronous reset while idle.
2. Start pulse while busy.
3. Synchronous reset during an operation.
4. Successful operation after reset.
5. Monitor checks for done pulse behavior.

An intentional in-flight reset abort is not counted as a completed
scoreboard transaction.

## Recorded Results

- Scoreboard: 18 PASS, 0 FAIL.
- Functional coverage: 40/40 bins (100%).
- Regression: 5/5 seeds passed.
- UVM errors: 0.
- UVM fatals: 0.
- Assertion failures: 0.

The results are simulation-based and apply to the tested scenarios.

## Regression Seeds

101, 202, 303, 404, 505

## Simulator

Verilator 5.052

UVM source: external uvm-core installation.

## Reproduction

From the repository root:

    cd sim
    make check
    make run
    ./regression.sh

See the README for dependency setup.
