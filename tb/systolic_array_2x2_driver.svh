class systolic_array_2x2_driver extends uvm_driver #(systolic_array_2x2_item);
  `uvm_component_utils(systolic_array_2x2_driver)

  virtual systolic_array_2x2_if vif;

  function new(string name = "systolic_array_2x2_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual systolic_array_2x2_if)::get(this, "", "vif", vif))
      `uvm_fatal("DRV_NO_VIF", "Virtual interface 'vif' was not found in uvm_config_db")
  endfunction

  task run_phase(uvm_phase phase);
    systolic_array_2x2_item req;
    int timeout_cycles;

    wait (vif.rst === 1'b0);

    forever begin
      seq_item_port.get_next_item(req);

      // Drive only on falling edges; the DUT samples on rising edges.
      @(negedge vif.clk);
      vif.a00 = req.a00; vif.a01 = req.a01;
      vif.a10 = req.a10; vif.a11 = req.a11;
      vif.b00 = req.b00; vif.b01 = req.b01;
      vif.b10 = req.b10; vif.b11 = req.b11;
      vif.start = 1'b1;

      @(negedge vif.clk);
      vif.start = 1'b0;

      // A reset during an operation is an intentional abort in Batch 4.
      timeout_cycles = 0;
      while ((vif.done !== 1'b1) &&
             (vif.rst !== 1'b1) &&
             (timeout_cycles < 12)) begin
        @(negedge vif.clk);
        timeout_cycles++;
      end

      if (vif.rst === 1'b1) begin
        `uvm_info("DRV_ABORT", "Transaction aborted by synchronous reset; no completion expected", UVM_MEDIUM)
      end
      else if (vif.done === 1'b1) begin
        `uvm_info("DRV_DONE", "DUT completed transaction", UVM_MEDIUM)
      end
      else begin
        `uvm_error("DRV_TIMEOUT", "DUT did not assert done within 12 falling-edge samples")
      end

      // Wait one rising edge so monitor observes completion/reset before item_done.
      @(posedge vif.clk);
      seq_item_port.item_done();
    end
  endtask
endclass
