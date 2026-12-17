class systolic_array_2x2_agent extends uvm_agent;
  `uvm_component_utils(systolic_array_2x2_agent)

  systolic_array_2x2_sequencer sequencer;
  systolic_array_2x2_driver driver;
  systolic_array_2x2_monitor monitor;

  function new(string name = "systolic_array_2x2_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    monitor = systolic_array_2x2_monitor::type_id::create("monitor", this);
    if (is_active == UVM_ACTIVE) begin
      sequencer = systolic_array_2x2_sequencer::type_id::create("sequencer", this);
      driver = systolic_array_2x2_driver::type_id::create("driver", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (is_active == UVM_ACTIVE)
      driver.seq_item_port.connect(sequencer.seq_item_export);
  endfunction
endclass
