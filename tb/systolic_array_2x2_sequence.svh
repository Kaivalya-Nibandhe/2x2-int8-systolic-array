class systolic_array_2x2_directed_sequence extends uvm_sequence #(systolic_array_2x2_item);
  `uvm_object_utils(systolic_array_2x2_directed_sequence)

  function new(string name = "systolic_array_2x2_directed_sequence");
    super.new(name);
  endfunction

  task body();
    systolic_array_2x2_item req;

    req = systolic_array_2x2_item::type_id::create("req");
    start_item(req);

    // WHY: Directed values avoid depending on the external Z3 solver in Batch 1.
    req.a00 = 1; req.a01 = 2;
    req.a10 = 3; req.a11 = 4;
    req.b00 = 5; req.b01 = 6;
    req.b10 = 7; req.b11 = 8;

    finish_item(req);
    `uvm_info("SEQ_DIRECTED", "Submitted A=[[1,2],[3,4]], B=[[5,6],[7,8]]", UVM_MEDIUM)
  endtask
endclass
