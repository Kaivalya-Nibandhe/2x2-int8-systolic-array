class systolic_array_2x2_env extends uvm_env;
  `uvm_component_utils(systolic_array_2x2_env)

  systolic_array_2x2_agent agent;
  systolic_array_2x2_scoreboard scoreboard;
  systolic_array_2x2_coverage coverage;

  function new(string name = "systolic_array_2x2_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent = systolic_array_2x2_agent::type_id::create("agent", this);
    scoreboard = systolic_array_2x2_scoreboard::type_id::create("scoreboard", this);
    coverage = systolic_array_2x2_coverage::type_id::create("coverage", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agent.monitor.analysis_port.connect(scoreboard.analysis_export);
    agent.monitor.analysis_port.connect(coverage.analysis_export);
  endfunction
endclass
