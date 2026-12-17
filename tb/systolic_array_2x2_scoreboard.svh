class systolic_array_2x2_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(systolic_array_2x2_scoreboard)

  uvm_analysis_imp #(systolic_array_2x2_item, systolic_array_2x2_scoreboard) analysis_export;
  int unsigned pass_count;
  int unsigned fail_count;

  function new(string name = "systolic_array_2x2_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    analysis_export = new("analysis_export", this);
    pass_count = 0;
    fail_count = 0;
  endfunction

  // Independent golden model: widen signed INT8 operands before multiplication.
  function void write(systolic_array_2x2_item tr);
    int signed exp_c00, exp_c01, exp_c10, exp_c11;
    bit match_all;

    exp_c00 = (int'(tr.a00) * int'(tr.b00)) + (int'(tr.a01) * int'(tr.b10));
    exp_c01 = (int'(tr.a00) * int'(tr.b01)) + (int'(tr.a01) * int'(tr.b11));
    exp_c10 = (int'(tr.a10) * int'(tr.b00)) + (int'(tr.a11) * int'(tr.b10));
    exp_c11 = (int'(tr.a10) * int'(tr.b01)) + (int'(tr.a11) * int'(tr.b11));

    match_all = (tr.c00 === exp_c00) && (tr.c01 === exp_c01) &&
                (tr.c10 === exp_c10) && (tr.c11 === exp_c11);

    if (match_all) begin
      pass_count++;
      `uvm_info("SB_PASS",
        $sformatf("PASS txn %0d: expected/actual C=[[ %0d,%0d ],[ %0d,%0d ]]",
                  pass_count + fail_count, exp_c00, exp_c01, exp_c10, exp_c11), UVM_LOW)
    end
    else begin
      fail_count++;
      `uvm_error("SB_MISMATCH",
        $sformatf("FAIL txn %0d | expected=[[ %0d,%0d ],[ %0d,%0d ]] actual=[[ %0d,%0d ],[ %0d,%0d ]] | A=[[ %0d,%0d ],[ %0d,%0d ]] B=[[ %0d,%0d ],[ %0d,%0d ]]",
          pass_count + fail_count, exp_c00, exp_c01, exp_c10, exp_c11,
          tr.c00, tr.c01, tr.c10, tr.c11,
          tr.a00, tr.a01, tr.a10, tr.a11,
          tr.b00, tr.b01, tr.b10, tr.b11))
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SB_SUMMARY", $sformatf("Scoreboard summary: PASS=%0d FAIL=%0d", pass_count, fail_count), UVM_NONE)
    if (fail_count != 0)
      `uvm_error("SB_FINAL", "One or more matrix multiplication comparisons failed")
  endfunction
endclass
