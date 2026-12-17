
class master_driver extends uvm_driver #(axi_seq_item);
  `uvm_component_utils(master_driver)

  virtual axi_intf intf;
  axi_seq_item item;

  function new(string name = "master_driver", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual axi_intf)::get(this, "", "vif", intf)) begin
      `uvm_fatal("DRIVER", "FAILED to set interface in config db")
    end
  endfunction

  virtual task run_phase(uvm_phase phase);
    reset_intf();

    forever begin
      seq_item_port.get_next_item(item);
      drive(item);
      seq_item_port.item_done();
    end
  endtask

  task drive(axi_seq_item item);
    case (item.cmd)
      axi_seq_item#()::write: drive_write(item);
      axi_seq_item#()::read:  drive_read(item);
      default: `uvm_error("DRIVER", $sformatf("Unsupported AXI command: %0d", item.cmd))
    endcase
  endtask

  task drive_write(axi_seq_item item);
    `uvm_info("DRIVER", $sformatf("Starting AXI Write: addr=%0h data=%0h", item.awaddr, item.wdata), UVM_MEDIUM)

    @(negedge intf.ACLK);
    intf.AWID    <= item.awid;
    intf.AWADDR  <= item.awaddr;
    intf.AWLEN   <= item.awlen;
    intf.AWSIZE  <= item.awsize;
    intf.AWBURST <= item.awburst;
    intf.AWLOCK  <= item.awlock;
    intf.AWCACHE <= item.awcache;
    intf.AWPROT  <= item.awprot;
    intf.AWQOS    <= item.awqos;
    intf.AWREGION <= item.awregion;
    intf.AWUSER   <= item.awuser;
    intf.AWVALID <= 1'b1;

    if (item.awready_stall_cycles > 0) begin
      intf.AWREADY_FORCE_LOW <= 1'b1;
      repeat (item.awready_stall_cycles) @(posedge intf.ACLK);
      @(negedge intf.ACLK);
      intf.AWREADY_FORCE_LOW <= 1'b0;
    end

    do begin
      @(posedge intf.ACLK);
    end while (intf.AWREADY !== 1'b1);

    @(negedge intf.ACLK);
    intf.AWVALID <= 1'b0;

    // Master-side delay: put the data on the bus but hold WVALID LOW. The slave
    // has already raised WREADY, so this gives WVALID=0 / WREADY=1 cycles.
    if (item.wvalid_delay_cycles > 0) begin
      intf.WDATA <= item.wdata;
      intf.WSTRB <= item.wstrb;
      intf.WUSER <= item.wuser;
      repeat (item.wvalid_delay_cycles) @(posedge intf.ACLK);
      @(negedge intf.ACLK);
    end

    for (int unsigned beat = 0; beat <= item.awlen; beat++) begin
      intf.WDATA  <= item.wdata;
      intf.WSTRB  <= item.wstrb;
      intf.WUSER  <= item.wuser;
      intf.WLAST  <= (beat == item.awlen);
      intf.WVALID <= 1'b1;

      if (beat == 0 && item.wd_stall_cycles > 0) begin
        intf.WREADY_FORCE_LOW <= 1'b1;
        repeat (item.wd_stall_cycles) @(posedge intf.ACLK);
        @(negedge intf.ACLK);
        intf.WREADY_FORCE_LOW <= 1'b0;
      end

      do begin
        @(posedge intf.ACLK);
      end while (intf.WREADY !== 1'b1);
      @(negedge intf.ACLK);
    end

    intf.WVALID <= 1'b0;
    intf.WLAST  <= 1'b0;

    // Hold BREADY low for N cycles after BVALID rises (B channel backpressure)
    if (item.bready_stall_cycles > 0) begin
      do begin
        @(posedge intf.ACLK);
      end while (intf.BVALID !== 1'b1);
      repeat (item.bready_stall_cycles) @(posedge intf.ACLK);
      @(negedge intf.ACLK);
    end
    intf.BREADY <= 1'b1;
    do begin
      @(posedge intf.ACLK);
    end while (!(intf.BVALID && intf.BREADY));
    item.bresp = intf.BRESP;
    @(negedge intf.ACLK);
    intf.BREADY <= 1'b0;

    `uvm_info("DRIVER", $sformatf("AW/W/B handshake complete: resp=%0d", item.bresp), UVM_MEDIUM)
  endtask

  task drive_read(axi_seq_item item);
    `uvm_info("DRIVER", $sformatf("Starting AXI Read: addr=%0h", item.araddr), UVM_MEDIUM)

    @(negedge intf.ACLK);
    intf.ARID    <= item.arid;
    intf.ARADDR  <= item.araddr;
    intf.ARLEN   <= item.arlen;
    intf.ARSIZE  <= item.arsize;
    intf.ARBURST <= item.arburst;
    intf.ARLOCK  <= item.arlock;
    intf.ARCACHE <= item.arcache;
    intf.ARPROT  <= item.arprot;
    intf.ARQOS    <= item.arqos;
    intf.ARREGION <= item.arregion;
    intf.ARUSER   <= item.aruser;
    intf.ARVALID <= 1'b1;

    if (item.arready_stall_cycles > 0) begin
      intf.ARREADY_FORCE_LOW <= 1'b1;
      repeat (item.arready_stall_cycles) @(posedge intf.ACLK);
      @(negedge intf.ACLK);
      intf.ARREADY_FORCE_LOW <= 1'b0;
    end

    do begin
      @(posedge intf.ACLK);
    end while (intf.ARREADY !== 1'b1);

    @(negedge intf.ACLK);
    intf.ARVALID <= 1'b0;

    // Hold RREADY low for N cycles after RVALID rises (R channel backpressure)
    if (item.rready_stall_cycles > 0) begin
      do begin
        @(posedge intf.ACLK);
      end while (intf.RVALID !== 1'b1);
      repeat (item.rready_stall_cycles) @(posedge intf.ACLK);
      @(negedge intf.ACLK);
    end
    intf.RREADY <= 1'b1;

    for (int unsigned beat = 0; beat <= item.arlen; beat++) begin
      do begin
        @(posedge intf.ACLK);
      end while (!(intf.RVALID && intf.RREADY));
      item.rdata = intf.RDATA;
      item.rresp = intf.RRESP;
      item.rlast = intf.RLAST;
    end

    @(negedge intf.ACLK);
    intf.RREADY <= 1'b0;

    `uvm_info("DRIVER", $sformatf("AR/R handshake complete: rdata=%0h rresp=%0d rlast=%0b", item.rdata, item.rresp, item.rlast), UVM_MEDIUM)
  endtask

  virtual task reset_intf();
    intf.ARESETn <= 1'b0;
    intf.AWVALID <= 1'b0;
    intf.WVALID  <= 1'b0;
    intf.BREADY  <= 1'b0;
    intf.ARVALID <= 1'b0;
    intf.RREADY  <= 1'b0;
    // Sideband signals are optional: drive their AXI default (0) until used
    intf.AWQOS <= '0;  intf.AWREGION <= '0;  intf.AWUSER <= '0;  intf.WUSER <= '0;
    intf.ARQOS <= '0;  intf.ARREGION <= '0;  intf.ARUSER <= '0;

    repeat (5) @(posedge intf.ACLK);
    @(negedge intf.ACLK);
    intf.ARESETn <= 1'b1;
  endtask
endclass