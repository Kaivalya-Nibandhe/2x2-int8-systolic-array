class systolic_array_2x2_monitor extends uvm_monitor;
  `uvm_component_utils(systolic_array_2x2_monitor)

  virtual systolic_array_2x2_if vif;
  uvm_analysis_port #(systolic_array_2x2_item) analysis_port;

  logic signed [7:0] saved_a00, saved_a01, saved_a10, saved_a11;
  logic signed [7:0] saved_b00, saved_b01, saved_b10, saved_b11;
  bit transaction_pending;
  bit previous_done;

  function new(string name = "systolic_array_2x2_monitor", uvm_component parent = null);
    super.new(name, parent);
    analysis_port = new("analysis_port", this);
    transaction_pending = 0;
    previous_done = 0;
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual systolic_array_2x2_if)::get(this, "", "vif", vif))
      `uvm_fatal("MON_NO_VIF", "Virtual interface 'vif' was not found in uvm_config_db")
  endfunction

  task run_phase(uvm_phase phase);
    systolic_array_2x2_item observed;

    forever begin
      @(posedge vif.clk);
      if (vif.rst) begin
        transaction_pending = 0;
        previous_done = 0;
      end
      else begin
        // done must be a single-cycle pulse and must not overlap busy.
        if (vif.done && previous_done)
          `uvm_error("PROTO_DONE_WIDTH", "done remained asserted for more than one sampled clock")
        if (vif.done && vif.busy)
          `uvm_error("PROTO_DONE_BUSY", "busy and done were asserted simultaneously")
        previous_done = vif.done;

        // Capture only starts accepted by the DUT while idle.
        if (vif.start && !vif.busy) begin
          saved_a00 = vif.a00; saved_a01 = vif.a01;
          saved_a10 = vif.a10; saved_a11 = vif.a11;
          saved_b00 = vif.b00; saved_b01 = vif.b01;
          saved_b10 = vif.b10; saved_b11 = vif.b11;
          transaction_pending = 1;
        end

        if (vif.done && transaction_pending) begin
          observed = systolic_array_2x2_item::type_id::create("observed");
          observed.a00 = saved_a00; observed.a01 = saved_a01;
          observed.a10 = saved_a10; observed.a11 = saved_a11;
          observed.b00 = saved_b00; observed.b01 = saved_b01;
          observed.b10 = saved_b10; observed.b11 = saved_b11;
          observed.c00 = vif.c00; observed.c01 = vif.c01;
          observed.c10 = vif.c10; observed.c11 = vif.c11;

          `uvm_info("MON_DONE",
            $sformatf("Observed C=[[ %0d, %0d ],[ %0d, %0d ]]",
                      observed.c00, observed.c01, observed.c10, observed.c11), UVM_MEDIUM)
          analysis_port.write(observed);
          transaction_pending = 0;
        end
      end
    end
  endtask
endclass
