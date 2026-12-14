class test_base extends uvm_test;
  `uvm_component_utils(test_base)

  axi_env env;

  function new(string name = "test_base", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = axi_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    `uvm_info("TEST", "Starting directed burst and AWLEN coverage sweep", UVM_LOW)

    run_b2b(2'b00, 8'd0, 4'hF, 0);
    run_b2b(2'b00, 8'd1, 4'hF, 0);
    run_b2b(2'b00, 8'd4, 4'hF, 0);
    run_b2b(2'b00, 8'd16, 4'hF, 0);

    run_b2b(2'b01, 8'd0, 4'hF, 0);
    run_b2b(2'b01, 8'd1, 4'hF, 0);
    run_b2b(2'b01, 8'd4, 4'hF, 0);
    run_b2b(2'b01, 8'd16, 4'hF, 0);

    run_b2b(2'b10, 8'd1, 4'hF, 0);
    run_b2b(2'b10, 8'd3, 4'hF, 0);
    run_b2b(2'b10, 8'd7, 4'hF, 0);
    run_b2b(2'b10, 8'd15, 4'hF, 0);

    `uvm_info("TEST", "Directed burst and AWLEN coverage sweep completed", UVM_LOW)
    phase.drop_objection(this);
  endtask

  task run_b2b(bit [1:0] burst, bit [7:0] length,
               bit [3:0] strobes, int unsigned aw_stall);
    axi_write_read_b2b_sequence seq;
    seq = axi_write_read_b2b_sequence::type_id::create("seq", this);
    if (!seq.randomize() with {
      burst_type == local::burst;
      len == local::length;
      wstrb == local::strobes;
      awready_stall_cycles == local::aw_stall;
    }) begin
      `uvm_fatal("TEST", "Failed to randomize burst and length configuration")
    end
    seq.start(env.agent.sequencer);
  endtask
endclass

class axi_write_read_b2b_normal_test extends test_base;
  `uvm_component_utils(axi_write_read_b2b_normal_test)

  function new(string name = "axi_write_read_b2b_normal_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b(2'b01, 8'd0, 4'hF, 0);
    `uvm_info("TEST", "AXI normal write/read test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

class axi_write_read_b2b_incr_test extends test_base;
  `uvm_component_utils(axi_write_read_b2b_incr_test)

  function new(string name = "axi_write_read_b2b_incr_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b(2'b01, 8'd7, 4'hF, 0);
    `uvm_info("TEST", "AXI INCR burst write/read test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

class axi_write_read_b2b_wrapper_test extends test_base;
  `uvm_component_utils(axi_write_read_b2b_wrapper_test)

  function new(string name = "axi_write_read_b2b_wrapper_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b(2'b10, 8'd3, 4'hF, 0);
    `uvm_info("TEST", "AXI WRAP burst write/read test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

class axi_write_read_b2b_fixed_test extends test_base;
  `uvm_component_utils(axi_write_read_b2b_fixed_test)

  function new(string name = "axi_write_read_b2b_fixed_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b(2'b00, 8'd3, 4'hF, 0);
    `uvm_info("TEST", "AXI FIXED burst write/read test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
WSTRB allows individual byte lanes to be selectively enabled during a write transaction.
*/
class axi_write_strobe_partial_byte_test extends test_base;
  `uvm_component_utils(axi_write_strobe_partial_byte_test)

  function new(string name = "axi_write_strobe_partial_byte_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b(2'b01, 8'd0, 4'b0101, 0);
    `uvm_info("TEST", "AXI partial-byte strobe test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
WSTRB asserted on every byte lane enables the full data word.
*/
class axi_write_strobe_full_byte_test extends test_base;
  `uvm_component_utils(axi_write_strobe_full_byte_test)

  function new(string name = "axi_write_strobe_full_byte_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b(2'b01, 8'd0, 4'hF, 0);
    `uvm_info("TEST", "AXI full-byte strobe test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

class axi_write_read_backpressure_AWvalid_stability_test extends test_base;
  `uvm_component_utils(axi_write_read_backpressure_AWvalid_stability_test)

  function new(string name = "axi_write_read_backpressure_AWvalid_stability_test",
               uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b(2'b01, 8'd0, 4'hF, 3);
    `uvm_info("TEST", "AXI AWVALID stability under backpressure test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass
