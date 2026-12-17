class systolic_array_2x2_test extends uvm_test;
  `uvm_component_utils(systolic_array_2x2_test)

  systolic_array_2x2_env env;
  virtual systolic_array_2x2_if vif;

  function new(string name = "systolic_array_2x2_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = systolic_array_2x2_env::type_id::create("env", this);
    if (!uvm_config_db#(virtual systolic_array_2x2_if)::get(this, "", "vif", vif))
      `uvm_fatal("TEST_NO_VIF", "Virtual interface 'vif' was not found in uvm_config_db")
  endfunction

  task check_idle_reset();
    wait (vif.rst === 1'b0);
    @(negedge vif.clk);
    vif.start = 0;
    vif.rst = 1;
    repeat (2) @(posedge vif.clk);
    @(negedge vif.clk);

    if ((vif.busy !== 1'b0) || (vif.done !== 1'b0) ||
        (vif.c00 !== 0) || (vif.c01 !== 0) ||
        (vif.c10 !== 0) || (vif.c11 !== 0)) begin
      `uvm_error("RESET_IDLE", "Idle reset did not clear busy/done/accumulator outputs")
    end
    else begin
      `uvm_info("RESET_IDLE_PASS", "Idle synchronous reset cleared control and accumulator outputs", UVM_LOW)
    end

    vif.rst = 0;
  endtask

  task test_start_while_busy();
    systolic_array_2x2_directed_sequence seq;
    seq = systolic_array_2x2_directed_sequence::type_id::create("busy_start_seq");

    fork
      begin
        seq.start(env.agent.sequencer);
      end
      begin
        wait (vif.busy === 1'b1);
        // Move away from the driver's start-deassert edge before injecting.
        repeat (1) @(posedge vif.clk);
        #1;
        @(negedge vif.clk);
        vif.start = 1'b1;
        @(posedge vif.clk);
        #1;
        if (vif.busy !== 1'b1)
          `uvm_error("BUSY_START_FAIL", "DUT left busy state after a start pulse that should be ignored")
        else
          `uvm_info("BUSY_START_PASS", "DUT remained busy after an injected start pulse", UVM_LOW)
        @(negedge vif.clk);
        vif.start = 1'b0;
      end
    join
  endtask

  task test_reset_during_compute();
    systolic_array_2x2_directed_sequence seq;
    seq = systolic_array_2x2_directed_sequence::type_id::create("reset_abort_seq");

    fork
      begin
        seq.start(env.agent.sequencer);
      end
      begin
        wait (vif.busy === 1'b1);
        @(posedge vif.clk);
        #1;
        vif.rst = 1'b1;
        `uvm_info("RESET_INFLIGHT", "Asserted synchronous reset during active computation", UVM_LOW)
        repeat (2) @(posedge vif.clk);
        #1;
        if ((vif.busy !== 1'b0) || (vif.done !== 1'b0) ||
            (vif.c00 !== 0) || (vif.c01 !== 0) ||
            (vif.c10 !== 0) || (vif.c11 !== 0)) begin
          `uvm_error("RESET_INFLIGHT_FAIL", "Reset during computation did not clear DUT state")
        end
        else begin
          `uvm_info("RESET_INFLIGHT_PASS", "In-flight reset aborted operation and cleared outputs", UVM_LOW)
        end
        vif.start = 0;
        vif.rst = 0;
      end
    join
  endtask

  task run_phase(uvm_phase phase);
    systolic_array_2x2_directed_sequence directed_seq;
    systolic_array_2x2_directed_sequence recovery_seq;
    systolic_array_2x2_corner_sequence corner_seq;
    systolic_array_2x2_random_sequence random_seq;

    phase.raise_objection(this);
    `uvm_info("TEST_START", "Batch 4: reset, busy-start, recovery, corner and random tests", UVM_LOW)

    check_idle_reset();

    // Baseline directed multiplication.
    directed_seq = systolic_array_2x2_directed_sequence::type_id::create("directed_seq");
    directed_seq.start(env.agent.sequencer);

    // A second start while busy must be ignored; only the original operation is scored.
    test_start_while_busy();

    // Deliberately abort one in-flight operation with synchronous reset.
    test_reset_during_compute();

    // Prove the DUT accepts and computes a new operation after reset recovery.
    recovery_seq = systolic_array_2x2_directed_sequence::type_id::create("recovery_seq");
    recovery_seq.start(env.agent.sequencer);

    // Consecutive transactions without another reset.
    corner_seq = systolic_array_2x2_corner_sequence::type_id::create("corner_seq");
    corner_seq.start(env.agent.sequencer);

    random_seq = systolic_array_2x2_random_sequence::type_id::create("random_seq");
    random_seq.start(env.agent.sequencer);

    repeat (3) @(posedge vif.clk);

    // 1 directed + 1 busy-start transaction + 1 recovery + 5 corner + 10 random.
    if (env.scoreboard.pass_count != 18) begin
      `uvm_error("TEST_COUNT", $sformatf("Expected 18 completed transactions, observed %0d passes", env.scoreboard.pass_count))
    end
    if (env.scoreboard.fail_count != 0) begin
      `uvm_error("TEST_FAIL_COUNT", $sformatf("Scoreboard recorded %0d failures", env.scoreboard.fail_count))
    end

    `uvm_info("TEST_DONE", "Batch 4 control and arithmetic scenarios completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass
