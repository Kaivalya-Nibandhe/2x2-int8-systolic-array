class systolic_array_2x2_item extends uvm_sequence_item;
  rand logic signed [7:0] a00, a01, a10, a11;
  rand logic signed [7:0] b00, b01, b10, b11;

  logic signed [31:0] c00, c01, c10, c11;

  // WHY: Field macros enable standard UVM print/copy/compare/record automation.
  `uvm_object_utils_begin(systolic_array_2x2_item)
    `uvm_field_int(a00, UVM_ALL_ON)
    `uvm_field_int(a01, UVM_ALL_ON)
    `uvm_field_int(a10, UVM_ALL_ON)
    `uvm_field_int(a11, UVM_ALL_ON)
    `uvm_field_int(b00, UVM_ALL_ON)
    `uvm_field_int(b01, UVM_ALL_ON)
    `uvm_field_int(b10, UVM_ALL_ON)
    `uvm_field_int(b11, UVM_ALL_ON)
    `uvm_field_int(c00, UVM_ALL_ON)
    `uvm_field_int(c01, UVM_ALL_ON)
    `uvm_field_int(c10, UVM_ALL_ON)
    `uvm_field_int(c11, UVM_ALL_ON)
  `uvm_object_utils_end

  // WHY: Each field is an 8-bit signed value; this documents the legal INT8 range.
  constraint c_int8_range {
    a00 inside {[-128:127]}; a01 inside {[-128:127]};
    a10 inside {[-128:127]}; a11 inside {[-128:127]};
    b00 inside {[-128:127]}; b01 inside {[-128:127]};
    b10 inside {[-128:127]}; b11 inside {[-128:127]};
  }

  function new(string name = "systolic_array_2x2_item");
    super.new(name);
  endfunction
endclass
