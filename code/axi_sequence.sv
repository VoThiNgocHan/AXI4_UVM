class axi_write_sequence extends uvm_sequence #(axi_seq_item);
    `uvm_object_utils(axi_write_sequence)
    axi_seq_item write_trans;
    
    rand bit [15:0] addr;
    rand bit [31:0] data;
    rand bit [1:0] burst_type; // 00:FIXED, 01:INCR, 10:WRAP
    rand bit [7:0] len; //awlen: so beat -1
    rand bit [2:0] size; // 000:1byte, 001:2bytes, 010:4bytes, 011:8bytes, 100:16bytes, 101:32bytes, 110:64bytes, 111:128bytes
    rand bit [7:0] id;
    rand bit [3:0] wstrb;
    rand int unsigned awready_stall_cycles;

    constraint default_c{
        soft addr == 16'h1200;
        soft data == 32'hA5A55A5A;
        soft size == 3'b010; //4bytes
        soft id == 8'h00;
        soft wstrb == 4'hF;
        soft awready_stall_cycles == 0;
        awready_stall_cycles inside {[0:5]};
        burst_type inside {2'b00, 2'b01, 2'b10};
        if (burst_type == 2'b10)
            len inside {8'd1, 8'd3, 8'd7, 8'd15};
    }


    function new(string name = "axi_write_sequence");
        super.new(name);
    endfunction


    task body();
        write_trans = axi_seq_item#()::type_id::create("write_trans");
        start_item(write_trans);
        if(!write_trans.randomize() with {
            cmd     == write;
            awid    == local::id;
            awaddr  == local::addr;
            awlen   == local::len;
            awsize  == local::size;
            awburst == local::burst_type;

            wdata   == local::data;
            wstrb   == local::wstrb;
            wlast   == 1'b1;
            awready_stall_cycles == local::awready_stall_cycles;
        }) begin
            `uvm_fatal("axi_write_sequence", "Failed to randomize write transaction")
        end
        finish_item(write_trans);
        `uvm_info("WRITE_SEQ", "AXI Write transaction completed", UVM_LOW)
    endtask

endclass


class axi_read_sequence extends uvm_sequence #(axi_seq_item);
    `uvm_object_utils(axi_read_sequence)
    axi_seq_item read_trans;

    rand bit [15:0] addr;
    rand bit [1:0] burst_type; // 00:FIXED, 01:INCR, 10:WRAP
    rand bit [7:0] len; //awlen: so beat -1
    rand bit [2:0] size; // 000:1byte, 001:2bytes, 010:4bytes, 011:8bytes, 100:16bytes, 101:32bytes, 110:64bytes, 111:128bytes
    rand bit [7:0] id;

    constraint default_c{
        soft addr == 16'h1200;
        soft size == 3'b010; //4bytes
        soft id == 8'h00;
        burst_type inside {2'b00, 2'b01, 2'b10};
        if (burst_type == 2'b10)
            len inside {8'd1, 8'd3, 8'd7, 8'd15};
    }

    function new(string name = "axi_read_sequence");
        super.new(name);
    endfunction

    task body();
        read_trans = axi_seq_item#()::type_id::create("read_trans");
        start_item(read_trans);
        if(!read_trans.randomize() with {
            cmd     == read;
            arid    == local::id;
            araddr  == local::addr;
            arlen   == local::len;
            arsize  == local::size;
            arburst == local::burst_type;
        }) begin
            `uvm_fatal("axi_read_sequence", "Failed to randomize read transaction")
        end
        finish_item(read_trans);
        `uvm_info("READ_SEQ", "AXI Read transaction completed", UVM_LOW)
    endtask
endclass

class axi_write_read_b2b_sequence extends uvm_sequence #(axi_seq_item);
  `uvm_object_utils(axi_write_read_b2b_sequence)

  axi_write_sequence write_seq;
  axi_read_sequence read_seq;

  bit [15:0] addr = 16'h1200;
  bit [31:0] data = 32'hA5A55A5A;
  bit [2:0] size = 3'b010;
  rand bit [1:0] burst_type;
  rand bit [7:0] len;
  rand bit [3:0] wstrb;
  rand int unsigned awready_stall_cycles;

  constraint c_burst_length {
    burst_type inside {2'b00, 2'b01, 2'b10};
    if (burst_type == 2'b10)
      len inside {8'd1, 8'd3, 8'd7, 8'd15};
    wstrb inside {[4'h0:4'hF]};
    awready_stall_cycles inside {[0:5]};
  }

  function new(string name = "axi_sequence_b2b");
    super.new(name);
  endfunction

  virtual task body();
    //write 
    write_seq = axi_write_sequence::type_id::create("write_seq");
    write_seq.addr = addr;
    write_seq.data = data;
    write_seq.size = size;
    write_seq.burst_type = burst_type;
    write_seq.len = len;
    write_seq.wstrb = wstrb;
    write_seq.awready_stall_cycles = awready_stall_cycles;
    write_seq.start(m_sequencer);

    //read
    read_seq = axi_read_sequence::type_id::create("read_seq");
    read_seq.addr = addr;
    read_seq.size = size;
    read_seq.burst_type = burst_type;
    read_seq.len = len;
    read_seq.start(m_sequencer);
    `uvm_info("SEQ_B2B", "AXI Write -> Read Back-to-Back sequence completed", UVM_LOW)
  endtask

endclass

