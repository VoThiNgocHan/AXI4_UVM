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
               bit [3:0] strobes, int unsigned aw_stall,
               bit [2:0] size = 3'b010,
               bit [7:0] id = 8'h00,
               bit [15:0] addr = 16'h1200);
    axi_write_read_b2b_sequence seq;
    seq = axi_write_read_b2b_sequence::type_id::create("seq", this);
    seq.size = size;
    seq.id   = id;
    seq.addr = addr;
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

  // Single-beat INCR write then read, with every field the coverage model needs
  task run_b2b_cfg(bit [15:0] addr, bit [31:0] data, bit [3:0] strobes,
                   bit [7:0] id = 8'h00,
                   bit [3:0] qos = 4'h0, bit [3:0] region = 4'h0,
                   bit [7:0] user = 8'h00, bit [7:0] wuser = 8'h00,
                   int unsigned w_stall = 0, int unsigned wvalid_delay = 0);
    axi_write_read_b2b_sequence seq;
    seq = axi_write_read_b2b_sequence::type_id::create("seq", this);
    seq.addr   = addr;
    seq.data   = data;
    seq.id     = id;
    seq.qos    = qos;
    seq.region = region;
    seq.user   = user;
    seq.wuser  = wuser;
    seq.wvalid_delay_cycles = wvalid_delay;
    if (!seq.randomize() with {
      burst_type == 2'b01;
      len == 8'd0;
      wstrb == local::strobes;
      awready_stall_cycles == 0;
      wready_stall_cycles  == local::w_stall;
    }) begin
      `uvm_fatal("TEST", "Failed to randomize run_b2b_cfg configuration")
    end
    seq.start(env.agent.sequencer);
  endtask

  // Same as run_b2b, plus explicit backpressure on the W, B, AR and R channels
  task run_b2b_stall(bit [1:0] burst, bit [7:0] length, bit [3:0] strobes,
                     int unsigned aw_stall, int unsigned w_stall,
                     int unsigned b_stall, int unsigned ar_stall,
                     int unsigned r_stall);
    axi_write_read_b2b_sequence seq;
    seq = axi_write_read_b2b_sequence::type_id::create("seq", this);
    if (!seq.randomize() with {
      burst_type == local::burst;
      len == local::length;
      wstrb == local::strobes;
      awready_stall_cycles == local::aw_stall;
      wready_stall_cycles  == local::w_stall;
      bready_stall_cycles  == local::b_stall;
      arready_stall_cycles == local::ar_stall;
      rready_stall_cycles  == local::r_stall;
    }) begin
      `uvm_fatal("TEST", "Failed to randomize backpressure configuration")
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

/*
Narrow transfers: AxSIZE smaller than the 32-bit data bus (1 and 2 bytes) for every
burst type and AxLEN range. AxSIZE=4 bytes is already swept by test_base.
*/
class axi_write_read_narrow_size_burst_test extends test_base;
  `uvm_component_utils(axi_write_read_narrow_size_burst_test)

  function new(string name = "axi_write_read_narrow_size_burst_test",
               uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    bit [2:0] sizes[]       = '{3'b000, 3'b001};
    bit [7:0] lin_lens[]    = '{8'd0, 8'd1, 8'd4, 8'd16}; // single/short/medium/long
    bit [7:0] wrap_lens[]   = '{8'd3, 8'd7};              // short/medium (legal WRAP)
    phase.raise_objection(this);
    foreach (sizes[s]) begin
      foreach (lin_lens[l]) begin
        run_b2b(2'b00, lin_lens[l], 4'hF, 0, sizes[s]);
        run_b2b(2'b01, lin_lens[l], 4'hF, 0, sizes[s]);
      end
      foreach (wrap_lens[l])
        run_b2b(2'b10, wrap_lens[l], 4'hF, 0, sizes[s]);
    end
    `uvm_info("TEST", "AXI narrow AxSIZE burst sweep completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
AxID x AxADDR sweep. Every AxID bin (0 / 1..127 / 128..255) is driven at its edge
values, and so is every AxADDR bin (0x0000..0x0FFF / 0x1000..0x3FFF / 0x4000..0xFFFF).
All addresses are 4-byte aligned (AxSIZE = 4 bytes). Single-beat transfers keep every
burst inside one 4 KB page: 0xFFFC + more beats would cross 4 KB and wrap past 0xFFFF.
Two extra bursts end exactly on a 4 KB page boundary without crossing it.
*/
class axi_write_read_id_addr_test extends test_base;
  `uvm_component_utils(axi_write_read_id_addr_test)

  function new(string name = "axi_write_read_id_addr_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    bit [7:0]  ids[]   = '{8'h00, 8'h01, 8'h7F, 8'h80, 8'hFF};
    bit [15:0] addrs[] = '{16'h0000, 16'h0FFC,   // low:  first / last word
                           16'h1000, 16'h3FFC,   // mid:  first / last word
                           16'h4000, 16'hFFFC};  // high: first / last word
    phase.raise_objection(this);
    foreach (ids[i])
      foreach (addrs[a])
        run_b2b(2'b01, 8'd0, 4'hF, 0, 3'b010, ids[i], addrs[a]);

    // INCR 4 beats x 4 bytes: 0x0FF0..0x0FFF, ends on the 4 KB boundary
    run_b2b(2'b01, 8'd3, 4'hF, 0, 3'b010, 8'h80, 16'h0FF0);
    // WRAP 4 beats x 4 bytes from 0x3FF8: wraps inside 0x3FF0..0x3FFF
    run_b2b(2'b10, 8'd3, 4'hF, 0, 3'b010, 8'hFF, 16'h3FF8);
    `uvm_info("TEST", "AXI ID x address sweep completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
Write data patterns x strobes x address range x W handshake states.
- WDATA: all zeros, all ones and a mixed pattern (WDATA_CP)
- WSTRB: all 16 values for each data pattern (WDATA_X_WSTRB). WSTRB = 0 is a legal
  AXI transfer that writes no byte.
- AWADDR: the low/mid/high ranges rotate under each data pattern (AWADDR_X_WDATA).
  Every transfer uses its own word, so the memory starts at 0 for each check.
- W handshake: on the full-strobe transfer of each pattern the master delays WVALID
  (WVALID=0/WREADY=1) and the slave then stalls WREADY (WVALID=1/WREADY=0).
  Idle (0/0) and handshake (1/1) cycles occur on every transfer
  (WDATA_X_WVALID_X_WREADY).
*/
class axi_write_data_strobe_test extends test_base;
  `uvm_component_utils(axi_write_data_strobe_test)

  function new(string name = "axi_write_data_strobe_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    bit [31:0] datas[] = '{32'h0000_0000, 32'hFFFF_FFFF, 32'hA5A5_5A5A};
    bit [15:0] bases[] = '{16'h0100, 16'h2000, 16'h8000};  // low / mid / high
    bit [15:0] addr;
    phase.raise_objection(this);
    foreach (datas[d]) begin
      for (int s = 0; s < 16; s++) begin
        addr = bases[s % 3] + 16'((d * 16 + s) * 4);
        if (s == 15)
          run_b2b_cfg(addr, datas[d], 4'(s), .w_stall(2), .wvalid_delay(2));
        else
          run_b2b_cfg(addr, datas[d], 4'(s));
      end
    end
    `uvm_info("TEST", "AXI write data x strobe sweep completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
Optional AXI4 sideband signals. AxQOS and AxREGION sweep all 16 values. AxUSER and
WUSER rotate through 0, a low value, a high value and 0xFF. axi_ram ignores these
signals, so this checks the master side only (driven, stable, sampled).
*/
class axi_sideband_qos_region_user_test extends test_base;
  `uvm_component_utils(axi_sideband_qos_region_user_test)

  function new(string name = "axi_sideband_qos_region_user_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    bit [7:0] users[] = '{8'h00, 8'h5A, 8'hA5, 8'hFF};  // zero / low / high / all ones
    phase.raise_objection(this);
    for (int v = 0; v < 16; v++)
      run_b2b_cfg(16'h1000 + 16'(v * 4), 32'hA5A5_5A5A, 4'hF, 8'h00,
                  .qos(4'(v)), .region(4'(v)),
                  .user(users[v % 4]), .wuser(users[(v + 1) % 4]));
    `uvm_info("TEST", "AXI QOS/REGION/USER sweep completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
WREADY held LOW while WVALID is HIGH: WDATA/WSTRB/WLAST must stay stable until WREADY.
*/
class axi_write_read_backpressure_WVALID_stability_test extends test_base;
  `uvm_component_utils(axi_write_read_backpressure_WVALID_stability_test)

  function new(string name = "axi_write_read_backpressure_WVALID_stability_test",
               uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b_stall(2'b01, 8'd0, 4'hF, 0, 3, 0, 0, 0);
    `uvm_info("TEST", "AXI WVALID stability under WREADY backpressure test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
BREADY held LOW while BVALID is HIGH: BID/BRESP must stay stable until BREADY.
*/
class axi_write_read_backpressure_BREADY_stability_test extends test_base;
  `uvm_component_utils(axi_write_read_backpressure_BREADY_stability_test)

  function new(string name = "axi_write_read_backpressure_BREADY_stability_test",
               uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b_stall(2'b01, 8'd0, 4'hF, 0, 0, 3, 0, 0);
    `uvm_info("TEST", "AXI BVALID stability under BREADY backpressure test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
ARREADY held LOW while ARVALID is HIGH: AR payload must stay stable and
ARREADY must arrive within MAXWAIT cycles.
*/
class axi_write_read_backpressure_ARvalid_stability_test extends test_base;
  `uvm_component_utils(axi_write_read_backpressure_ARvalid_stability_test)

  function new(string name = "axi_write_read_backpressure_ARvalid_stability_test",
               uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b_stall(2'b01, 8'd0, 4'hF, 0, 0, 0, 3, 0);
    `uvm_info("TEST", "AXI ARVALID stability under ARREADY backpressure test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
RREADY held LOW while RVALID is HIGH: RID/RDATA/RRESP/RLAST must stay stable
until RREADY.
*/
class axi_write_read_backpressure_RREADY_stability_test extends test_base;
  `uvm_component_utils(axi_write_read_backpressure_RREADY_stability_test)

  function new(string name = "axi_write_read_backpressure_RREADY_stability_test",
               uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b_stall(2'b01, 8'd3, 4'hF, 0, 0, 0, 0, 3);
    `uvm_info("TEST", "AXI RVALID stability under RREADY backpressure test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

/*
Backpressure on every handshake channel at once (AW, B, AR, R).
*/
class axi_write_read_backpressure_all_channels_test extends test_base;
  `uvm_component_utils(axi_write_read_backpressure_all_channels_test)

  function new(string name = "axi_write_read_backpressure_all_channels_test",
               uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_b2b_stall(2'b01, 8'd7, 4'hF, 2, 3, 4, 5, 2);
    run_b2b_stall(2'b10, 8'd3, 4'hF, 5, 1, 1, 1, 5);
    `uvm_info("TEST", "AXI all-channel backpressure test completed", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass
