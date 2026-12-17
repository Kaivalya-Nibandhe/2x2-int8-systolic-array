class systolic_array_2x2_sequencer extends uvm_sequencer #(systolic_array_2x2_item);
  `uvm_component_utils(systolic_array_2x2_sequencer)

  function new(string name = "systolic_array_2x2_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass
