class axi_functional_coverage extends uvm_subscriber #(axi_seq_item);
  `uvm_component_utils(axi_functional_coverage)

  virtual axi_intf intf;

  logic [7:0] awid_v, arid_v, bid_v, rid_v;
  logic [15:0] awaddr_v, araddr_v;
  logic [7:0] awlen_v, arlen_v;
  logic [2:0] awsize_v, arsize_v;
  logic [1:0] awburst_v, arburst_v;
  logic awlock_v, arlock_v;
  logic [3:0] awcache_v, arcache_v;
  logic [2:0] awprot_v, arprot_v;
  logic [31:0] wdata_v, rdata_v;
  logic [3:0] wstrb_v;
  logic wlast_v, rlast_v;
  logic [1:0] bresp_v, rresp_v;
  logic awvalid_v, awready_v, wvalid_v, wready_v;
  logic arvalid_v, arready_v, rvalid_v, rready_v;
  logic [3:0] awqos_v, arqos_v;
  logic [3:0] awregion_v, arregion_v;
  logic [7:0] awuser_v, wuser_v, buser_v, aruser_v, ruser_v, rstrb_v;
  logic [1:0] transfer_type_v;

  covergroup axi_cg;
    option.per_instance = 1;
    option.comment = "AXI functional coverage from AXI_Vplan.xlsx";

    AWID_CP:       coverpoint awid_v   { bins id0 = {0}; bins id_mid = {[1:127]}; bins id_high = {[128:255]}; }
    AWADDR_CP:     coverpoint awaddr_v { bins low = {[0:'h0FFF]}; bins mid = {[16'h1000:16'h3FFF]}; bins high = {[16'h4000:16'hFFFF]}; }
    AWLEN_CP:      coverpoint awlen_v  { bins single = {0}; bins short_len = {[1:3]}; bins medium_len = {[4:15]}; bins long_len = {[16:255]}; }
    // 32-bit data bus: only 1/2/4-byte transfers are legal. 8..128-byte sizes
    // violate AXI_WA_SIZE_CHECK, so they are illegal, not coverage goals.
    AWSIZE_CP:     coverpoint awsize_v {
      bins size_1byte = {3'b000};
      bins size_2byte = {3'b001};
      bins size_4byte = {3'b010};
      illegal_bins wider_than_bus = {[3'b011:3'b111]};
    }
    AWLOCK_CP:     coverpoint awlock_v { bins normal = {0}; bins exclusive = {1}; }
    AWPROT_CP:     coverpoint awprot_v { bins secure_unpriv_uninst = {0}; bins other[] = {[1:7]}; }
    AWQOS_CP:      coverpoint awqos_v  { bins qos[] = {[0:15]}; }
    AWCACHE_CP:    coverpoint awcache_v { bins nonbufferable = {0}; bins cacheable[] = {[1:15]}; }
    AWREGION_CP:   coverpoint awregion_v { bins regions[] = {[0:15]}; }
    // USER has no meaning defined by AXI, so covering all 255 values proves nothing:
    // cover the default, both halves of the range, and all ones.
    AWUSER_CP:     coverpoint awuser_v { bins default_zero = {0}; bins low = {[1:127]}; bins high = {[128:254]}; bins all_ones = {255}; }

    // 'default' bins are excluded from coverage, so "mixed" must be a real range
    WDATA_CP:      coverpoint wdata_v { bins zero = {0}; bins all_ones = {32'hFFFF_FFFF}; bins mixed = {[1:32'hFFFF_FFFE]}; }
    // Each of the 16 strobe values is in exactly one bin
    WSTRB_CP:      coverpoint wstrb_v { bins none = {0}; bins lower[] = {4'b0001,4'b0010,4'b0011}; bins upper[] = {4'b1100,4'b1000,4'b0100}; bins full = {4'b1111};
                                        bins other[] = {4'b0101,4'b0110,4'b0111,4'b1001,4'b1010,4'b1011,4'b1101,4'b1110}; }
    WLAST_CP:      coverpoint wlast_v { bins not_last = {0}; bins last = {1}; }
    WUSER_CP:      coverpoint wuser_v { bins default_zero = {0}; bins low = {[1:127]}; bins high = {[128:254]}; bins all_ones = {255}; }

    BID_CP:        coverpoint bid_v { bins id0 = {0}; bins id_mid = {[1:127]}; bins id_high = {[128:255]}; }
    // axi_ram hardwires BRESP = OKAY: EXOKAY(1), SLVERR(2), DECERR(3) never occur
    BRESP_CP:      coverpoint bresp_v {
      bins ok = {0};
      ignore_bins unsupported_responses = {1, 2, 3};
    }
    // axi_ram has no BUSER port: the interface ties it to 0. Non-zero values can
    // only be covered with a slave that drives BUSER.
    BUSER_CP:      coverpoint buser_v { bins default_zero = {0}; }

    ARID_CP:       coverpoint arid_v { bins id0 = {0}; bins id_mid = {[1:127]}; bins id_high = {[128:255]}; }
    ARADDR_CP:     coverpoint araddr_v { bins low = {[0:'h0FFF]}; bins mid = {[16'h1000:16'h3FFF]}; bins high = {[16'h4000:16'hFFFF]}; }
    ARLEN_CP:      coverpoint arlen_v { bins single = {0}; bins short_len = {[1:3]}; bins medium_len = {[4:15]}; bins long_len = {[16:255]}; }
    ARSIZE_CP:     coverpoint arsize_v {
      bins size_1byte = {3'b000};
      bins size_2byte = {3'b001};
      bins size_4byte = {3'b010};
      illegal_bins wider_than_bus = {[3'b011:3'b111]};
    }
    ARLOCK_CP:     coverpoint arlock_v { bins normal = {0}; bins exclusive = {1}; }
    ARPROT_CP:     coverpoint arprot_v { bins secure_unpriv_uninst = {0}; bins other[] = {[1:7]}; }
    ARQOS_CP:      coverpoint arqos_v { bins qos[] = {[0:15]}; }
    ARVALID_CP:    coverpoint arvalid_v { bins low = {0}; bins high = {1}; }
    ARREADY_CP:    coverpoint arready_v { bins low = {0}; bins high = {1}; }
    ARCACHE_CP:    coverpoint arcache_v { bins nonbufferable = {0}; bins cacheable[] = {[1:15]}; }
    ARREGION_CP:   coverpoint arregion_v { bins regions[] = {[0:15]}; }
    ARUSER_CP:     coverpoint aruser_v { bins default_zero = {0}; bins low = {[1:127]}; bins high = {[128:254]}; bins all_ones = {255}; }

    RID_CP:        coverpoint rid_v { bins id0 = {0}; bins id_mid = {[1:127]}; bins id_high = {[128:255]}; }
    RDATA_CP:      coverpoint rdata_v { bins zero = {0}; bins all_ones = {32'hFFFF_FFFF}; bins mixed = {[1:32'hFFFF_FFFE]}; }
    // axi_ram hardwires RRESP = OKAY: EXOKAY(1), SLVERR(2), DECERR(3) never occur
    RRESP_CP:      coverpoint rresp_v {
      bins ok = {0};
      ignore_bins unsupported_responses = {1, 2, 3};
    }
    RLAST_CP:      coverpoint rlast_v { bins not_last = {0}; bins last = {1}; }
    RVALID_CP:     coverpoint rvalid_v { bins low = {0}; bins high = {1}; }
    RREADY_CP:     coverpoint rready_v { bins low = {0}; bins high = {1}; }
    // axi_ram has no RUSER port: the interface ties it to 0 (same as BUSER_CP)
    RUSER_CP:      coverpoint ruser_v { bins default_zero = {0}; }
    // AXI4 has no read strobe: the valid read bytes follow from ARADDR/ARSIZE.
    // Kept because the vplan lists it; it records that no strobe is present.
    RSTRB_CP:      coverpoint rstrb_v { bins not_present = {0}; }
    AWVALID_CP:    coverpoint awvalid_v { bins low = {0}; bins high = {1}; }
    AWREADY_CP:    coverpoint awready_v { bins low = {0}; bins high = {1}; }
    WVALID_CP:     coverpoint wvalid_v { bins low = {0}; bins high = {1}; }
    WREADY_CP:     coverpoint wready_v { bins low = {0}; bins high = {1}; }
    TRANSFER_TYPE_CP: coverpoint transfer_type_v {
      bins blocking = {1};
      bins nonblocking = {0};
    }

    AWBURST_CP: coverpoint awburst_v {
      bins fixed         = {0};
      bins incr          = {1};
      bins wrap          = {2};
      ignore_bins reserved = {3};
    }

    ARBURST_CP: coverpoint arburst_v {
      bins fixed         = {0};
      bins incr          = {1};
      bins wrap          = {2};
      ignore_bins reserved = {3};
    }

    BURST_TYPE_CP: coverpoint awburst_v {
      bins fixed         = {0};
      bins incr          = {1};
      bins wrap          = {2};
      ignore_bins reserved = {3};
    }

    AWID_X_AWADDR: cross AWID_CP, AWADDR_CP;
    ARID_X_ARADDR: cross ARID_CP, ARADDR_CP;
    AWLEN_X_AWSIZE_X_AWBURST: cross AWLEN_CP, AWSIZE_CP, AWBURST_CP {
      // AWSIZE 3..7 are illegal_bins in AWSIZE_CP, so they are already excluded here
      // WRAP burst length must be 2, 4, 8 or 16 transfers
      ignore_bins wrap_illegal_len = binsof(AWBURST_CP.wrap) &&
                                     (binsof(AWLEN_CP.single) || binsof(AWLEN_CP.long_len));
    }
    ARLEN_X_ARSIZE_X_ARBURST: cross ARLEN_CP, ARSIZE_CP, ARBURST_CP;
    WDATA_X_WSTRB: cross WDATA_CP, WSTRB_CP;
    RDATA_X_RSTRB: cross RDATA_CP, RSTRB_CP;
    BID_X_BRESP: cross BID_CP, BRESP_CP;
    //Cross coverage between read response id and read data
    RID_X_RDATA: cross RID_CP, RDATA_CP;
    RID_X_RRESP: cross RID_CP, RRESP_CP;
    ARBURST_X_ARLEN_X_ARSIZE: cross ARBURST_CP, ARLEN_CP, ARSIZE_CP;
    AWBURST_X_AWLEN_X_AWSIZE: cross AWBURST_CP, AWLEN_CP, AWSIZE_CP;
    AWADDR_X_WDATA: cross AWADDR_CP, WDATA_CP;
    ARADDR_X_RDATA: cross ARADDR_CP, RDATA_CP;
    TRANSFER_X_BURST: cross TRANSFER_TYPE_CP, BURST_TYPE_CP;
    // Non-OKAY responses are ignore_bins in BRESP_CP, so they are excluded here too
    AWADDR_X_WDATA_X_BRESP: cross AWADDR_CP, WDATA_CP, BRESP_CP;
    AWADDR_X_AWVALID_X_AWREADY: cross AWADDR_CP, AWVALID_CP, AWREADY_CP;
    WDATA_X_WVALID_X_WREADY: cross WDATA_CP, WVALID_CP, WREADY_CP;
    ARADDR_X_ARVALID_X_ARREADY: cross ARADDR_CP, ARVALID_CP, ARREADY_CP;
    RDATA_X_RVALID_X_RREADY: cross RDATA_CP, RVALID_CP, RREADY_CP;
  endgroup

  function new(string name = "axi_functional_coverage",
               uvm_component parent = null);
    super.new(name, parent);
    axi_cg = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual axi_intf)::get(this, "", "vif", intf))
      `uvm_fatal("AXI_COV", "Interface not found in uvm_config_db")
  endfunction

  virtual task run_phase(uvm_phase phase);
    logic aw_stall_seen, ar_stall_seen, w_stall_seen, r_stall_seen;
    aw_stall_seen = 0;
    ar_stall_seen = 0;
    w_stall_seen = 0;
    r_stall_seen = 0;

    forever begin
      @(posedge intf.ACLK);
      awvalid_v = intf.AWVALID;
      awready_v = intf.AWREADY;
      wvalid_v = intf.WVALID;
      wready_v = intf.WREADY;
      arvalid_v = intf.ARVALID;
      arready_v = intf.ARREADY;
      rvalid_v = intf.RVALID;
      rready_v = intf.RREADY;

      if (intf.ARESETn) begin
        awaddr_v = intf.AWADDR;
        araddr_v = intf.ARADDR;
        wdata_v = intf.WDATA;
        rdata_v = intf.RDATA;
        wstrb_v = intf.WSTRB;
        wlast_v = intf.WLAST;
        rlast_v = intf.RLAST;
        awid_v = intf.AWID;
        arid_v = intf.ARID;
        bid_v = intf.BID;
        rid_v = intf.RID;
        awlen_v = intf.AWLEN;
        arlen_v = intf.ARLEN;
        awsize_v = intf.AWSIZE;
        arsize_v = intf.ARSIZE;
        awburst_v = intf.AWBURST;
        arburst_v = intf.ARBURST;
        awlock_v = intf.AWLOCK;
        arlock_v = intf.ARLOCK;
        awcache_v = intf.AWCACHE;
        arcache_v = intf.ARCACHE;
        awprot_v = intf.AWPROT;
        arprot_v = intf.ARPROT;
        bresp_v = intf.BRESP;
        rresp_v = intf.RRESP;
        // These were never assigned before, so they stayed X and hit no bin
        awqos_v = intf.AWQOS;
        arqos_v = intf.ARQOS;
        awregion_v = intf.AWREGION;
        arregion_v = intf.ARREGION;
        awuser_v = intf.AWUSER;
        wuser_v = intf.WUSER;
        aruser_v = intf.ARUSER;
        buser_v = intf.BUSER;
        ruser_v = intf.RUSER;
        rstrb_v = '0;  // no RSTRB signal in AXI4

        if (intf.AWVALID && !intf.AWREADY) aw_stall_seen = 1;
        if (intf.ARVALID && !intf.ARREADY) ar_stall_seen = 1;
        if (intf.WVALID && !intf.WREADY) w_stall_seen = 1;
        if (intf.RVALID && !intf.RREADY) r_stall_seen = 1;
        transfer_type_v = (aw_stall_seen || ar_stall_seen || w_stall_seen || r_stall_seen);

        axi_cg.sample();
      end
    end
  endtask

  virtual function void write(axi_seq_item t);
    awid_v = t.awid;
    awaddr_v = t.awaddr;
    awlen_v = t.awlen;
    awsize_v = t.awsize;
    awburst_v = t.awburst;
    awlock_v = t.awlock;
    awcache_v = t.awcache;
    awprot_v = t.awprot;
    arid_v = t.arid;
    araddr_v = t.araddr;
    arlen_v = t.arlen;
    arsize_v = t.arsize;
    arburst_v = t.arburst;
    arlock_v = t.arlock;
    arcache_v = t.arcache;
    arprot_v = t.arprot;
    wdata_v = t.wdata;
    wstrb_v = t.wstrb;
    wlast_v = t.wlast;
    bid_v = t.bid;
    bresp_v = t.bresp;
    rid_v = t.rid;
    rdata_v = t.rdata;
    rresp_v = t.rresp;
    rlast_v = t.rlast;
    awqos_v = t.awqos;
    awregion_v = t.awregion;
    awuser_v = t.awuser;
    wuser_v = t.wuser;
    buser_v = t.buser;
    arqos_v = t.arqos;
    arregion_v = t.arregion;
    aruser_v = t.aruser;
    ruser_v = t.ruser;
    rstrb_v = '0;
    transfer_type_v = ((t.awready_stall_cycles || t.arready_stall_cycles ||
                        t.wd_stall_cycles || t.bready_stall_cycles ||
                        t.rready_stall_cycles) != 0);
    axi_cg.sample();
  endfunction
endclass
