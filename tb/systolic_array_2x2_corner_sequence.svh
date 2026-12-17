class systolic_array_2x2_corner_sequence extends uvm_sequence #(systolic_array_2x2_item);
  `uvm_object_utils(systolic_array_2x2_corner_sequence)

  function new(string name = "systolic_array_2x2_corner_sequence");
    super.new(name);
  endfunction

  task send_case(string label,
      logic signed [7:0] a00, a01, a10, a11,
      logic signed [7:0] b00, b01, b10, b11);
    systolic_array_2x2_item req;
    req = systolic_array_2x2_item::type_id::create(label);
    start_item(req);
    req.a00=a00; req.a01=a01; req.a10=a10; req.a11=a11;
    req.b00=b00; req.b01=b01; req.b10=b10; req.b11=b11;
    finish_item(req);
    `uvm_info("CORNER_SEQ", $sformatf("Completed corner case: %s", label), UVM_MEDIUM)
  endtask

  task body();
    send_case("all_zero",       0,0,0,0,       0,0,0,0);
    send_case("all_max_pos",  127,127,127,127, 127,127,127,127);
    send_case("all_min_neg", -128,-128,-128,-128, -128,-128,-128,-128);
    send_case("mixed_sign",  -128,127,-1,1,    127,-128,1,-1);
    send_case("identity_like", 1,0,0,1,        -128,127,127,-128);
  endtask
endclass
