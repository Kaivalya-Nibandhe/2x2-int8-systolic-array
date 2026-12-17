class systolic_array_2x2_coverage extends
    uvm_subscriber #(systolic_array_2x2_item);

  `uvm_component_utils(systolic_array_2x2_coverage)

  int unsigned sampled_transactions;

  // Five bins for each of the eight INT8 operands.
  // Bit order: min, negative, zero, positive, max.
  bit [4:0] a00_hits, a01_hits, a10_hits, a11_hits;
  bit [4:0] b00_hits, b01_hits, b10_hits, b11_hits;

  covergroup operand_cg with function sample(
    int signed a00, int signed a01,
    int signed a10, int signed a11,
    int signed b00, int signed b01,
    int signed b10, int signed b11
  );
    option.per_instance = 1;

    a00_cp: coverpoint a00 {
      bins min = {-128};
      bins negative = {[-127:-1]};
      bins zero = {0};
      bins positive = {[1:126]};
      bins max = {127};
    }

    a01_cp: coverpoint a01 {
      bins min = {-128};
      bins negative = {[-127:-1]};
      bins zero = {0};
      bins positive = {[1:126]};
      bins max = {127};
    }

    a10_cp: coverpoint a10 {
      bins min = {-128};
      bins negative = {[-127:-1]};
      bins zero = {0};
      bins positive = {[1:126]};
      bins max = {127};
    }

    a11_cp: coverpoint a11 {
      bins min = {-128};
      bins negative = {[-127:-1]};
      bins zero = {0};
      bins positive = {[1:126]};
      bins max = {127};
    }

    b00_cp: coverpoint b00 {
      bins min = {-128};
      bins negative = {[-127:-1]};
      bins zero = {0};
      bins positive = {[1:126]};
      bins max = {127};
    }

    b01_cp: coverpoint b01 {
      bins min = {-128};
      bins negative = {[-127:-1]};
      bins zero = {0};
      bins positive = {[1:126]};
      bins max = {127};
    }

    b10_cp: coverpoint b10 {
      bins min = {-128};
      bins negative = {[-127:-1]};
      bins zero = {0};
      bins positive = {[1:126]};
      bins max = {127};
    }

    b11_cp: coverpoint b11 {
      bins min = {-128};
      bins negative = {[-127:-1]};
      bins zero = {0};
      bins positive = {[1:126]};
      bins max = {127};
    }
  endgroup

  function new(
    string name = "systolic_array_2x2_coverage",
    uvm_component parent = null
  );
    super.new(name, parent);

    operand_cg = new();
    sampled_transactions = 0;

    a00_hits = 0; a01_hits = 0;
    a10_hits = 0; a11_hits = 0;
    b00_hits = 0; b01_hits = 0;
    b10_hits = 0; b11_hits = 0;
  endfunction

  function automatic int bin_index(input logic signed [7:0] value);
    if (value == -128)
      return 0;
    else if (value == 127)
      return 4;
    else if (value < 0)
      return 1;
    else if (value == 0)
      return 2;
    else
      return 3;
  endfunction

  function void write(systolic_array_2x2_item t);

    // Retain native SystemVerilog covergroup sampling.
    operand_cg.sample(
      t.a00, t.a01, t.a10, t.a11,
      t.b00, t.b01, t.b10, t.b11
    );

    // Explicit bin-hit tracking for the UVM summary.
    a00_hits[bin_index(t.a00)] = 1'b1;
    a01_hits[bin_index(t.a01)] = 1'b1;
    a10_hits[bin_index(t.a10)] = 1'b1;
    a11_hits[bin_index(t.a11)] = 1'b1;

    b00_hits[bin_index(t.b00)] = 1'b1;
    b01_hits[bin_index(t.b01)] = 1'b1;
    b10_hits[bin_index(t.b10)] = 1'b1;
    b11_hits[bin_index(t.b11)] = 1'b1;

    sampled_transactions++;
  endfunction

  function int unsigned get_bin_hits();
    bit [39:0] all_hits;
    int unsigned hits;

    all_hits = {
      a00_hits, a01_hits, a10_hits, a11_hits,
      b00_hits, b01_hits, b10_hits, b11_hits
    };

    hits = 0;

    for (int i = 0; i < 40; i++) begin
      if (all_hits[i])
        hits++;
    end

    return hits;
  endfunction

  function void report_phase(uvm_phase phase);
    int unsigned hits;
    real coverage_percent;

    super.report_phase(phase);

    hits = get_bin_hits();
    coverage_percent = (100.0 * hits) / 40.0;

    `uvm_info(
      "COV_SUMMARY",
      $sformatf(
        "Functional Coverage: %0.2f%% (%0d/40 bins); Transactions sampled=%0d",
        coverage_percent, hits, sampled_transactions
      ),
      UVM_LOW
    )
  endfunction

endclass
