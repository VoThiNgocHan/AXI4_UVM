class axi_seq_item #(
    parameter int data_width = 32,
    parameter int addr_width = 16,
    parameter int strb_width = (data_width / 8),
    parameter int id_width = 8
) extends uvm_sequence_item;

//quy định số chu kỳ mà testbench sẽ giữ WREADY=0.
  rand int unsigned wd_stall_cycles;
  constraint c_wd_stall {
    wd_stall_cycles inside {[0:5]};
}

rand int unsigned bready_stall_cycles;
  constraint c_default_bready_stall {
    soft bready_stall_cycles == 0;
  }

  rand int unsigned awready_stall_cycles;
  constraint c_default_awready_stall {
    soft awready_stall_cycles == 0;
  }

  rand int unsigned arready_stall_cycles;
  constraint c_default_arready_stall {
    soft arready_stall_cycles == 0;
  }

  rand int unsigned rready_stall_cycles;
  constraint c_default_rready_stall {
    soft rready_stall_cycles == 0;
  }

  // Cycles the master waits before raising WVALID after the AW handshake.
  // Lets the slave's WREADY be seen HIGH while WVALID is still LOW.
  rand int unsigned wvalid_delay_cycles;
  constraint c_wvalid_delay {
    soft wvalid_delay_cycles == 0;
    wvalid_delay_cycles inside {[0:5]};
  }

  constraint c_response_stall_cycles {
    bready_stall_cycles inside {[0:5]};
    awready_stall_cycles inside {[0:5]};
    arready_stall_cycles inside {[0:5]};
    rready_stall_cycles inside {[0:5]};
  }

  typedef axi_seq_item#(data_width, addr_width, strb_width, id_width) axi_seq_item;
  `uvm_object_param_utils(axi_seq_item)

  typedef enum bit {write = 1'b0, read = 1'b1} axi_cmd_e;

  rand axi_cmd_e cmd;

  rand logic [id_width-1:0] awid;
  rand logic [addr_width-1:0] awaddr;
  rand logic [7:0] awlen;
  rand logic [2:0] awsize;
  rand logic [1:0] awburst;
  rand logic awlock;
  rand logic [3:0] awcache;
  rand logic [2:0] awprot;

  rand logic [data_width-1:0] wdata;
  rand logic [strb_width-1:0] wstrb;
  rand logic wlast;

  logic [id_width-1:0] bid;
  logic [1:0] bresp;

  rand logic [id_width-1:0] arid;
  rand logic [addr_width-1:0] araddr;
  rand logic [7:0] arlen;
  rand logic [2:0] arsize;
  rand logic [1:0] arburst;
  rand logic arlock;
  rand logic [3:0] arcache;
  rand logic [2:0] arprot;

  logic [id_width-1:0] rid;
  logic [data_width-1:0] rdata;
  logic [1:0] rresp;
  logic rlast;

  // Optional AXI4 sideband signals; AXI defaults are 0 when unused
  rand logic [3:0] awqos, awregion, arqos, arregion;
  rand logic [7:0] awuser, wuser, aruser;
  logic [7:0] buser, ruser;

  constraint c_sideband_default {
    soft awqos == 0;  soft awregion == 0;  soft awuser == 0;  soft wuser == 0;
    soft arqos == 0;  soft arregion == 0;  soft aruser == 0;
  }

  constraint c_len {
    awlen inside {[0:255]};
    arlen inside {[0:255]};
  }

  constraint c_burst {
    awburst inside {2'b00, 2'b01, 2'b10};
    arburst inside {2'b00, 2'b01, 2'b10};
  }

  // AxSIZE must not exceed the data bus width (AXI_WA_SIZE_CHECK)
  constraint c_size {
    awsize inside {[0:$clog2(strb_width)]};
    arsize inside {[0:$clog2(strb_width)]};
  }

  function new(string name = "axi_seq_item");
    super.new(name);
  endfunction

  function void print_packet(string tag = "");
    $display("--%0s AXI ITEM----------", tag);
    $display("cmd: %s", cmd.name());
    $display("awid: %0h", awid);
    $display("awaddr: %0h", awaddr);
    $display("awlen: %0d", awlen);
    $display("wdata: %0h", wdata);
    $display("wstrb: %0h", wstrb);
    $display("wlast: %0b", wlast);
    $display("arid: %0h", arid);
    $display("araddr: %0h", araddr);
    $display("arlen: %0d", arlen);
    $display("rdata: %0h", rdata);
    $display("-------------------------------");
  endfunction

endclass