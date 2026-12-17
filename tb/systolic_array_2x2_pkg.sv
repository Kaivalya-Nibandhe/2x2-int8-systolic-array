package systolic_array_2x2_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "systolic_array_2x2_item.svh"
  `include "systolic_array_2x2_sequencer.svh"
  `include "systolic_array_2x2_sequence.svh"
  `include "systolic_array_2x2_corner_sequence.svh"
  `include "systolic_array_2x2_random_sequence.svh"
  `include "systolic_array_2x2_driver.svh"
  `include "systolic_array_2x2_monitor.svh"
  `include "systolic_array_2x2_agent.svh"
  `include "systolic_array_2x2_scoreboard.svh"
  `include "systolic_array_2x2_coverage.svh"
  `include "systolic_array_2x2_env.svh"
  `include "systolic_array_2x2_test.svh"
endpackage
