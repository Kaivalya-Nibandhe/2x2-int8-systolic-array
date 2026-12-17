
module systolic_array_2x2_assertions (
    input logic clk,
    input logic rst,
    input logic start,
    input logic busy,
    input logic done,

    input logic signed [31:0] c00,
    input logic signed [31:0] c01,
    input logic signed [31:0] c10,
    input logic signed [31:0] c11
);

    // ------------------------------------------------
    // ASSERTION 1: Synchronous reset clears DUT state
    // ------------------------------------------------

    property p_reset_clears_state;
        @(posedge clk)
        rst |=> (
            !busy && !done &&
            c00 == 0 && c01 == 0 &&
            c10 == 0 && c11 == 0
        );
    endproperty

    a_reset_clears_state:
        assert property (p_reset_clears_state)
        else $error("[SVA_FAIL] Reset did not clear DUT state");


    // ------------------------------------------------
    // ASSERTION 2: Accepted start causes busy
    // ------------------------------------------------

    property p_start_causes_busy;
        @(posedge clk) disable iff (rst)
        (start && !busy) |=> busy;
    endproperty

    a_start_causes_busy:
        assert property (p_start_causes_busy)
        else $error("[SVA_FAIL] Accepted start did not assert busy");


    // ------------------------------------------------
    // ASSERTION 3: Busy operation eventually completes
    // ------------------------------------------------

    property p_busy_eventually_done;
        @(posedge clk) disable iff (rst)
        busy |-> ##[1:4] done;
    endproperty

    a_busy_eventually_done:
        assert property (p_busy_eventually_done)
        else $error("[SVA_FAIL] Busy operation did not complete within four clocks");


    // ------------------------------------------------
    // ASSERTION 4: Done is exactly one clock pulse
    // ------------------------------------------------

    property p_done_one_cycle;
        @(posedge clk) disable iff (rst)
        done |=> !done;
    endproperty

    a_done_one_cycle:
        assert property (p_done_one_cycle)
        else $error("[SVA_FAIL] Done remained asserted for multiple clocks");


    // ------------------------------------------------
    // ASSERTION 5: Busy and done cannot be high together
    // ------------------------------------------------

    property p_done_not_busy;
        @(posedge clk) disable iff (rst)
        done |-> !busy;
    endproperty

    a_done_not_busy:
        assert property (p_done_not_busy)
        else $error("[SVA_FAIL] Busy and done asserted simultaneously");


    // ------------------------------------------------
    // ASSERTION 6: Start while busy does not interrupt
    // ------------------------------------------------

    property p_busy_start_ignored;
        @(posedge clk) disable iff (rst)
        (busy && start) |=> (busy || done);
    endproperty

    a_busy_start_ignored:
        assert property (p_busy_start_ignored)
        else $error("[SVA_FAIL] Start while busy interrupted the active operation");


    // ------------------------------------------------
    // ASSERTION 7: Output sign extension is correct
    // ------------------------------------------------

    property p_output_sign_extension;
        @(posedge clk) disable iff (rst)
        done |-> (
            c00[31:17] == {15{c00[16]}} &&
            c01[31:17] == {15{c01[16]}} &&
            c10[31:17] == {15{c10[16]}} &&
            c11[31:17] == {15{c11[16]}}
        );
    endproperty

    a_output_sign_extension:
        assert property (p_output_sign_extension)
        else $error("[SVA_FAIL] Incorrect 17-to-32-bit sign extension");


    // ------------------------------------------------
    // ASSERTION 8: Completed results within INT8 bounds
    // ------------------------------------------------

    property p_accumulator_range;
        @(posedge clk) disable iff (rst)
        done |-> (
            c00 >= -32'sd32512 && c00 <= 32'sd32768 &&
            c01 >= -32'sd32512 && c01 <= 32'sd32768 &&
            c10 >= -32'sd32512 && c10 <= 32'sd32768 &&
            c11 >= -32'sd32512 && c11 <= 32'sd32768
        );
    endproperty

    a_accumulator_range:
        assert property (p_accumulator_range)
        else $error("[SVA_FAIL] Accumulator result outside legal INT8 product-sum range");


    initial begin
        $display("[SVA] 8 assertion properties enabled");
    end

endmodule

