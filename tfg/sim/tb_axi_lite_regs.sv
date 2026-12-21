///////////////////////////////////////////
//
// Written: migued05@ucm.es
//
// Purpose: Testbench for the 64-bit AXI4-Lite slave register bank (axi_lite_regs.sv)
//
//
// A component of the Wally configurable RISC-V project.
//
// Part of TFG: DMA VGA controller integration on Wally RISC-V SoC
//
//
////////////////////////////////////////////////////////////////////////////////////////////////

//`timescale 1ns/1ps
module tb_axi_lite_regs;

  logic clk     = 1'b0;
  logic aresetn = 1'b0;

  logic        S_AXI_AWVALID = 1'b0;
  logic        S_AXI_AWREADY;
  logic [4:0]  S_AXI_AWADDR  = 5'b0;

  logic [63:0] S_AXI_WDATA   = 64'b0;
  logic [7:0]  S_AXI_WSTRB   = 8'b0;
  logic        S_AXI_WVALID  = 1'b0;
  logic        S_AXI_WREADY;

  logic        S_AXI_BVALID;
  logic        S_AXI_BREADY  = 1'b0;
  logic [1:0]  S_AXI_BRESP;

  logic        S_AXI_ARVALID = 1'b0;
  logic        S_AXI_ARREADY;
  logic [4:0]  S_AXI_ARADDR  = 5'b0;

  logic        S_AXI_RVALID;
  logic        S_AXI_RREADY  = 1'b0;
  logic [63:0] S_AXI_RDATA;
  logic [1:0]  S_AXI_RRESP;

  int test_number = 0;
  int errors = 0;
  int proto_errors = 0;

  axi_lite_regs dut (
    .clk           (clk),
    .aresetn       (aresetn),
    .S_AXI_AWVALID (S_AXI_AWVALID),
    .S_AXI_AWREADY (S_AXI_AWREADY),
    .S_AXI_AWADDR  (S_AXI_AWADDR),
    .S_AXI_WDATA   (S_AXI_WDATA),
    .S_AXI_WSTRB   (S_AXI_WSTRB),
    .S_AXI_WVALID  (S_AXI_WVALID),
    .S_AXI_WREADY  (S_AXI_WREADY),
    .S_AXI_BVALID  (S_AXI_BVALID),
    .S_AXI_BREADY  (S_AXI_BREADY),
    .S_AXI_BRESP   (S_AXI_BRESP),
    .S_AXI_ARVALID (S_AXI_ARVALID),
    .S_AXI_ARREADY (S_AXI_ARREADY),
    .S_AXI_ARADDR  (S_AXI_ARADDR),
    .S_AXI_RVALID  (S_AXI_RVALID),
    .S_AXI_RREADY  (S_AXI_RREADY),
    .S_AXI_RDATA   (S_AXI_RDATA),
    .S_AXI_RRESP   (S_AXI_RRESP)
  );

  // 100MHz clock (10ns period)
  always begin
        clk = 1'b0; #5;
        clk = 1'b1; #5;
    end

  // Rule 1: AWREADY=1 shouldnt be while BVALID=1
  always @(posedge clk) begin
    if (aresetn && S_AXI_AWREADY && S_AXI_BVALID) begin
      $display("[ERROR] Broken rule: AWREADY=1 and BVALID=1 in t=%0t", $time);
      proto_errors++;
    end
  end

  // Auxiliar task to write
  task automatic axi_write(
    input logic [4:0] addr,
    input logic [63:0] data,
    input logic [7:0] strb, // Byte enables
    input int bready_delay = 0  // To simulate a busy master, we can delay the BREADY signal by a number of clock cycles (backpressure)
    );
      @(negedge clk);
      S_AXI_AWADDR  = addr;
      S_AXI_AWVALID = 1'b1;
      S_AXI_WDATA   = data;
      S_AXI_WSTRB   = strb;
      S_AXI_WVALID  = 1'b1;
      S_AXI_BREADY  = (bready_delay == 0) ? 1'b1 : 1'b0;

      // Wait for handshake on write address and write data channels
      do @(posedge clk);
      while (!(S_AXI_AWREADY && S_AXI_WREADY));
      @(negedge clk);
      S_AXI_AWVALID <= 1'b0;
      S_AXI_WVALID  <= 1'b0;

      if(bready_delay > 0) begin  // We simulate backpressure by leaving BREADY = 0 for bready_delay cicles
        repeat (bready_delay) begin
          @(posedge clk);
          if (S_AXI_BVALID !== 1'b1 || S_AXI_BRESP !== 2'b00) begin
            $display("[ERROR] BVALID or BRESP incorrect in backressure (addr 0x%02h)", addr);
            errors++;
          end
        end
        @(negedge clk);
        S_AXI_BREADY = 1'b1;
      end

      // Wait for handshake on response channel
      do @(posedge clk);
      while (!(S_AXI_BVALID && S_AXI_BREADY));
      if(S_AXI_BRESP !== 2'b00) begin
        $display("[ERROR] BRESP incorrect (%b) in addr 0x%02h",S_AXI_BRESP, addr);
        errors++;
      end
      @(posedge clk);
      S_AXI_BREADY <= 1'b0;
    endtask

  // Auxiliar task to read and check the value of a register
  task automatic axi_read_check(
    input logic [4:0] addr,
    input logic [63:0] expected,
    input int rready_delay = 0  // To simulate a busy master
  );
      @(negedge clk);
      S_AXI_ARADDR = addr;
      S_AXI_ARVALID = 1'b1;
      S_AXI_RREADY = (rready_delay == 0) ? 1'b1 : 1'b0;

      // Wait for handshake on read address channel
      do @(posedge clk);
      while (!(S_AXI_ARVALID && S_AXI_ARREADY));
      @(negedge clk);
      S_AXI_ARVALID = 1'b0;

      if (rready_delay > 0) begin
        S_AXI_ARADDR = ~addr; // Change the address to check that the slave ignores it while RREADY=0
        repeat (rready_delay) begin
          @(posedge clk);
          if (S_AXI_RVALID !== 1'b1 || S_AXI_RDATA !== expected || S_AXI_ARREADY !== 1'b0) begin
            $display("[ERROR] R channel incorrect in backpressure (addr 0x%02h)", addr);
            errors++;
          end
        end
        @(negedge clk);
        S_AXI_RREADY = 1'b1;
      end

      // Wait for handshake on read data channel
      do @(posedge clk);
      while (!(S_AXI_RVALID && S_AXI_RREADY));
      if (S_AXI_RDATA !== expected || S_AXI_RRESP !== 2'b00) begin
        $display("[ERROR] Reading from addr 0x%02h: expected 0x%016h, got 0x%016h, RRESP=%b", addr, expected, S_AXI_RDATA, S_AXI_RRESP);
        errors++;
      end else begin
        $display("[CORRECT] Reading from addr 0x%02h: got 0x%016h", addr, S_AXI_RDATA);
      end
      @(negedge clk);
      S_AXI_RREADY = 1'b0;
    endtask

// Test sequence
  initial begin
    // ---Test 1: Reset (check that xVALID is 0 after reset and that all registers are clean)---
    test_number = 1;
    $display("[TEST %0d] Reset", test_number);
    aresetn = 1'b0;
    repeat (5) @(posedge clk);  // Wait for a few cycles
    if (S_AXI_BVALID !== 1'b0 || S_AXI_RVALID !== 1'b0) begin
      $display("[ERROR] BVALID or RVALID is 1 after reset");
      errors++;
    end
    @(negedge clk);
    aresetn = 1'b1;
    axi_read_check(5'h00, 64'h0); // Check that all registers are 0 after reset
    axi_read_check(5'h08, 64'h0);
    axi_read_check(5'h10, 64'h0);
    axi_read_check(5'h18, 64'h0);

    // ---Test 2: 64-bit write and read---
    test_number = 2;
    $display("[TEST %0d] 64-bit write and read", test_number);
    axi_write(5'h00, 64'h0123456789ABCDEF, 8'hFF);  // To check byte order / swapped bytes
    axi_write(5'h08, 64'hFFFFFFFFFFFFFFFF, 8'hFF);  // To check bits stuck at 0 and full 64 bit width
    axi_write(5'h10, 64'hAAAAAAAAAAAAAAAA, 8'hFF);  // To check shorts between adjacent bits (1010 pattern)
    axi_write(5'h18, 64'h5555555555555555, 8'hFF);  // To check shorts between adjacent bits (0101 pattern)

    axi_read_check(5'h00, 64'h0123456789ABCDEF);
    axi_read_check(5'h08, 64'hFFFFFFFFFFFFFFFF);
    axi_read_check(5'h10, 64'hAAAAAAAAAAAAAAAA);
    axi_read_check(5'h18, 64'h5555555555555555);

    // ---Test 3: Partial WSTRB mask and WSTRB=0 (aborted write)---
    // Note: At this moment after Test 2, the registers contain:
    // 5'h00: 64'h0123456789ABCDEF
    // 5'h08: 64'hFFFFFFFFFFFFFFFF
    // 5'h10: 64'hAAAAAAAAAAAAAAAA
    // 5'h18: 64'h5555555555555555
    test_number = 3;
    $display("[TEST %0d] Partial WSTRB mask and WSTRB=0", test_number);

    axi_write(5'h04, 64'hAAAABBBB00000000, 8'hF0); // Write only the upper 4 bytes, plus 5'h04 is not aligned to 64-bit but addr[4:3] == 00 (5'h04 = 00100, same as 5'h00 = 00000)
    axi_read_check(5'h00, 64'hAAAABBBB89ABCDEF); // Lower 4 bytes should remain unchanged (89ABCDEF)

    axi_write(5'h00, 64'h0000111122223333, 8'h00); // WSTRB=0, write aborted and should be ignored
    axi_read_check(5'h00, 64'hAAAABBBB89ABCDEF);

    // ---Test 4: AWVALID arrives earlier than WVALID---
    test_number = 4;
    $display("[TEST %0d] AWVALID and WVALID out of sync", test_number);
    @(negedge clk);
    S_AXI_AWADDR  = 5'h10;
    S_AXI_AWVALID = 1'b1;
    S_AXI_WVALID  = 1'b0;
    S_AXI_BREADY  = 1'b1;
    repeat (2) begin
      @(posedge clk);
      if(S_AXI_AWREADY !== 1'b0 || S_AXI_WREADY !== 1'b0) begin
        $display("[ERROR] AW was accepted before WVALID=1");
        errors++;
      end
    end
    @(negedge clk);
    S_AXI_WDATA   = 64'h0123456789ABCDEF; // Overwrites previous value in 5'h10 (AAAAAAAAAAAAAAAA)
    S_AXI_WSTRB   = 8'hFF;
    S_AXI_WVALID  = 1'b1;
    do @(posedge clk);
    while (!(S_AXI_AWREADY && S_AXI_WREADY));
    @(negedge clk);
    S_AXI_AWVALID = 1'b0;
    S_AXI_WVALID  = 1'b0;
    @(posedge clk);
    while (!(S_AXI_BVALID && S_AXI_BREADY));
    if (S_AXI_BRESP !== 2'b00) begin
      $display("[ERROR] BRESP incorrect (%b) in addr 0x%02h",S_AXI_BRESP, 5'h10);
      errors++;
    end
    @(negedge clk);
    S_AXI_BREADY = 1'b0;
    axi_read_check(5'h10, 64'h0123456789ABCDEF);





  end




  endmodule
