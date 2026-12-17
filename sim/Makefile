SHELL := /bin/bash
VERILATOR ?= verilator
UVM_HOME ?= $(HOME)/uvm-core
UVM_SRC := $(UVM_HOME)/src
RTL_DIR := ../rtl
TB_DIR := ../tb
OBJ_DIR := obj_dir
TOP := tb
SEED ?= 12345

RTL := $(RTL_DIR)/systolic_pe.sv $(RTL_DIR)/systolic_array_2x2.sv
TB := $(TB_DIR)/systolic_array_2x2_if.sv \
      $(TB_DIR)/systolic_array_2x2_assertions.sv \
      $(TB_DIR)/systolic_array_2x2_pkg.sv \
      $(TB_DIR)/tb.sv

VFLAGS := --binary --timing --trace --assert --coverage-user --top-module $(TOP) \
          -Wno-fatal -Wno-TIMESCALEMOD -DUVM_NO_DPI \
          +incdir+$(UVM_SRC) +incdir+$(TB_DIR) \
          --Mdir $(OBJ_DIR) --build-jobs 1

.PHONY: all build run clean check
all: run

check:
	@test -f "$(UVM_SRC)/uvm_pkg.sv" || (echo "ERROR: UVM source not found at $(UVM_SRC)"; exit 1)
	@command -v $(VERILATOR) >/dev/null || (echo "ERROR: verilator not found"; exit 1)
	@mkdir -p ../logs
	@echo "Verilator: $$($(VERILATOR) --version)"
	@echo "UVM source: $(UVM_SRC)"

build: check
	$(VERILATOR) $(VFLAGS) $(UVM_SRC)/uvm_pkg.sv $(RTL) $(TB)

run: build
	@echo "Running Batch 3 self-checking UVM test with seed $(SEED)"
	@set -o pipefail; ./$(OBJ_DIR)/V$(TOP) +UVM_NO_RELNOTES +verilator+seed+$(SEED) 2>&1 | tee ../logs/batch3_run.log

clean:
	rm -rf $(OBJ_DIR)
