module axi_lite_regs (
    // AXI signals
    input  logic        clk,
    input  logic        aresetn,

    input  logic        S_AXI_AWVALID,
    output logic        S_AXI_AWREADY,
    input  logic [4:0]  S_AXI_AWADDR,

    input  logic [63:0] S_AXI_WDATA,
    input  logic [7:0]  S_AXI_WSTRB,
    input  logic        S_AXI_WVALID,
    output logic        S_AXI_WREADY,

    output logic        S_AXI_BVALID,
    input  logic        S_AXI_BREADY,
    output logic [1:0]  S_AXI_BRESP,

    input  logic        S_AXI_ARVALID,
    output logic        S_AXI_ARREADY,
    input  logic [4:0]  S_AXI_ARADDR,

    output logic        S_AXI_RVALID,
    input  logic        S_AXI_RREADY,
    output logic [63:0] S_AXI_RDATA,
    output logic [1:0]  S_AXI_RRESP);

    logic [63:0] reg_ctrl;      // 0x00
    logic [63:0] reg_status;    // 0x08
    logic [63:0] reg_src_addr;  // 0x10
    logic [63:0] reg_dest_data; // 0x18

    logic       awready;
    logic       bvalid;
    logic [4:0] awaddr;

    assign S_AXI_AWREADY = awready;
    assign S_AXI_WREADY  = awready;
    assign S_AXI_BVALID  = bvalid;
    assign S_AXI_BRESP   = 2'b00;
    assign awaddr        = S_AXI_AWADDR;

    always_ff @(posedge clk) begin : aw_channel_handshake
        if (!aresetn) awready <= 1'b0;
        else begin
            awready <= !awready
                        && (S_AXI_AWVALID && S_AXI_WVALID)
                        && (!S_AXI_BVALID || S_AXI_BREADY);
        end
    end

    always_ff @(posedge clk) begin : bvalid_ff
        if (!aresetn)          bvalid <= 1'b0;
        else if (awready)      bvalid <= 1'b1;
        else if (S_AXI_BREADY) bvalid <= 1'b0;
    end

    always_ff @(posedge clk) begin : wdata_ff
        if (!aresetn) begin
            reg_ctrl      <= 64'b0;
            reg_status    <= 64'b0;
            reg_src_addr  <= 64'b0;
            reg_dest_data <= 64'b0;
        end else if (awready) begin
            case (awaddr[4:3])
                2'b00: for (int i = 0; i < 8; i++)
                           if (S_AXI_WSTRB[i]) reg_ctrl[8*i +: 8]      <= S_AXI_WDATA[8*i +: 8];
                2'b01: for (int i = 0; i < 8; i++)
                           if (S_AXI_WSTRB[i]) reg_status[8*i +: 8]    <= S_AXI_WDATA[8*i +: 8];
                2'b10: for (int i = 0; i < 8; i++)
                           if (S_AXI_WSTRB[i]) reg_src_addr[8*i +: 8]  <= S_AXI_WDATA[8*i +: 8];
                2'b11: for (int i = 0; i < 8; i++)
                           if (S_AXI_WSTRB[i]) reg_dest_data[8*i +: 8] <= S_AXI_WDATA[8*i +: 8];
                default: ;
            endcase
        end
    end

    logic        arready;
    logic        rvalid;
    logic [4:0]  araddr;
    logic [63:0] rdata;
    logic        read_ready;

    assign S_AXI_ARREADY = arready;
    assign S_AXI_RVALID  = rvalid;
    assign S_AXI_RDATA   = rdata;
    assign S_AXI_RRESP   = 2'b00;
    assign araddr        = S_AXI_ARADDR;
    assign arready       = !S_AXI_RVALID;
    assign read_ready    = (S_AXI_ARVALID && S_AXI_ARREADY);

    always_ff @(posedge clk) begin : rvalid_ff
        if (!aresetn)          rvalid <= 1'b0;
        else if (read_ready)   rvalid <= 1'b1;
        else if (S_AXI_RREADY) rvalid <= 1'b0;
    end

    always_ff @(posedge clk) begin : rdata_ff
        if (!aresetn) rdata <= 64'b0;
        else if (read_ready) begin
            case (araddr[4:3])
                2'b00:   rdata <= reg_ctrl;
                2'b01:   rdata <= reg_status;
                2'b10:   rdata <= reg_src_addr;
                2'b11:   rdata <= reg_dest_data;
                default: rdata <= 64'b0;
            endcase
        end
    end

endmodule
