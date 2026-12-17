class systolic_array_2x2_random_sequence extends uvm_sequence #(systolic_array_2x2_item);
  `uvm_object_utils(systolic_array_2x2_random_sequence)
  int unsigned num_transactions = 10;

  function new(string name = "systolic_array_2x2_random_sequence");
    super.new(name);
  endfunction

  task body();
    systolic_array_2x2_item req;
    repeat (num_transactions) begin
      req = systolic_array_2x2_item::type_id::create("random_req");
      start_item(req);
      // Seeded simulator PRNG; assignment truncates to 8 bits, interpreted signed.
      // This deliberately avoids item.randomize() until the Z3 solver is installed.
      req.a00 = $urandom_range(0,255); req.a01 = $urandom_range(0,255);
      req.a10 = $urandom_range(0,255); req.a11 = $urandom_range(0,255);
      req.b00 = $urandom_range(0,255); req.b01 = $urandom_range(0,255);
      req.b10 = $urandom_range(0,255); req.b11 = $urandom_range(0,255);
      finish_item(req);
    end
    `uvm_info("RANDOM_SEQ", $sformatf("Submitted %0d seeded pseudo-random transactions", num_transactions), UVM_LOW)
  endtask
endclass
