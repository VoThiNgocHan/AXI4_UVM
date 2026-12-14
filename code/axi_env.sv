import uvm_pkg::*;
`include "uvm_macros.svh"

class axi_env extends uvm_env;

    `uvm_component_utils(axi_env)

    master_agent  agent;
    axi_scoreboard scoreboard;
    axi_functional_coverage functional_coverage;

    function new(string name = "axi_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        agent = master_agent::type_id::create("agent", this);
        scoreboard = axi_scoreboard::type_id::create("scoreboard", this);
        functional_coverage = axi_functional_coverage::type_id::create("functional_coverage", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        agent.monitor.monitor_port.connect(scoreboard.analysis_export);
        agent.monitor.monitor_port.connect(functional_coverage.analysis_export);
    endfunction

endclass