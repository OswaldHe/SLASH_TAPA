// ==============================================================
// Vitis HLS - High-Level Synthesis from C, C++ and OpenCL v2025.1 (64-bit)
// Tool Version Limit: 2025.05
// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// 
// ==============================================================
`timescale 1ns/1ps
module indexer_top_control_s_axi
#(parameter
    C_S_AXI_ADDR_WIDTH = 12,
    C_S_AXI_DATA_WIDTH = 32
)(
    input  wire                          ACLK,
    input  wire                          ARESET,
    input  wire                          ACLK_EN,
    input  wire [C_S_AXI_ADDR_WIDTH-1:0] AWADDR,
    input  wire                          AWVALID,
    output wire                          AWREADY,
    input  wire [C_S_AXI_DATA_WIDTH-1:0] WDATA,
    input  wire [C_S_AXI_DATA_WIDTH/8-1:0] WSTRB,
    input  wire                          WVALID,
    output wire                          WREADY,
    output wire [1:0]                    BRESP,
    output wire                          BVALID,
    input  wire                          BREADY,
    input  wire [C_S_AXI_ADDR_WIDTH-1:0] ARADDR,
    input  wire                          ARVALID,
    output wire                          ARREADY,
    output wire [C_S_AXI_DATA_WIDTH-1:0] RDATA,
    output wire [1:0]                    RRESP,
    output wire                          RVALID,
    input  wire                          RREADY,
    output wire                          interrupt,
    output wire [31:0]                   L,
    output wire [31:0]                   L_doc_total,
    output wire [63:0]                   df_buffer_0,
    output wire [63:0]                   df_buffer_1,
    output wire [63:0]                   query_bitmap_mem_0,
    output wire [63:0]                   query_bitmap_mem_1,
    output wire [63:0]                   inst_mem,
    output wire [63:0]                   doc_mem_0,
    output wire [63:0]                   doc_mem_1,
    output wire [63:0]                   doc_mem_2,
    output wire [63:0]                   doc_mem_3,
    output wire [63:0]                   doc_mem_4,
    output wire [63:0]                   doc_mem_5,
    output wire [63:0]                   doc_mem_6,
    output wire [63:0]                   doc_mem_7,
    output wire [63:0]                   topk_id_mem_0,
    output wire [63:0]                   topk_id_mem_1,
    output wire                          ap_start,
    input  wire                          ap_done,
    input  wire                          ap_ready,
    input  wire                          ap_idle
);
//------------------------Address Info-------------------
// Protocol Used: ap_ctrl_hs
//
// 0x00 : Control signals
//        bit 0  - ap_start (Read/Write/SC)
//        bit 1  - ap_done (Read/COR)
//        bit 2  - ap_idle (Read)
//        bit 3  - ap_ready (Read/COR)
//        bit 7  - auto_restart (Read/Write)
//        bit 9  - interrupt (Read)
//        others - reserved
// 0x04 : Global Interrupt Enable Register
//        bit 0  - Global Interrupt Enable (Read/Write)
//        others - reserved
// 0x08 : IP Interrupt Enable Register (Read/Write)
//        bit 0 - enable ap_done interrupt (Read/Write)
//        others - reserved
// 0x0c : IP Interrupt Status Register (Read/TOW)
//        bit 0 - ap_done (Read/TOW)
//        others - reserved
// 0x10 : Data signal of L
//        bit 31~0 - L[31:0] (Read/Write)
// 0x14 : reserved
// 0x18 : Data signal of L_doc_total
//        bit 31~0 - L_doc_total[31:0] (Read/Write)
// 0x1c : reserved
// 0x20 : Data signal of df_buffer_0
//        bit 31~0 - df_buffer_0[31:0] (Read/Write)
// 0x24 : Data signal of df_buffer_0
//        bit 31~0 - df_buffer_0[63:32] (Read/Write)
// 0x28 : reserved
// 0x2c : Data signal of df_buffer_1
//        bit 31~0 - df_buffer_1[31:0] (Read/Write)
// 0x30 : Data signal of df_buffer_1
//        bit 31~0 - df_buffer_1[63:32] (Read/Write)
// 0x34 : reserved
// 0x38 : Data signal of query_bitmap_mem_0
//        bit 31~0 - query_bitmap_mem_0[31:0] (Read/Write)
// 0x3c : Data signal of query_bitmap_mem_0
//        bit 31~0 - query_bitmap_mem_0[63:32] (Read/Write)
// 0x40 : reserved
// 0x44 : Data signal of query_bitmap_mem_1
//        bit 31~0 - query_bitmap_mem_1[31:0] (Read/Write)
// 0x48 : Data signal of query_bitmap_mem_1
//        bit 31~0 - query_bitmap_mem_1[63:32] (Read/Write)
// 0x4c : reserved
// 0x50 : Data signal of inst_mem
//        bit 31~0 - inst_mem[31:0] (Read/Write)
// 0x54 : Data signal of inst_mem
//        bit 31~0 - inst_mem[63:32] (Read/Write)
// 0x58 : reserved
// 0x5c : Data signal of doc_mem_0
//        bit 31~0 - doc_mem_0[31:0] (Read/Write)
// 0x60 : Data signal of doc_mem_0
//        bit 31~0 - doc_mem_0[63:32] (Read/Write)
// 0x64 : reserved
// 0x68 : Data signal of doc_mem_1
//        bit 31~0 - doc_mem_1[31:0] (Read/Write)
// 0x6c : Data signal of doc_mem_1
//        bit 31~0 - doc_mem_1[63:32] (Read/Write)
// 0x70 : reserved
// 0x74 : Data signal of doc_mem_2
//        bit 31~0 - doc_mem_2[31:0] (Read/Write)
// 0x78 : Data signal of doc_mem_2
//        bit 31~0 - doc_mem_2[63:32] (Read/Write)
// 0x7c : reserved
// 0x80 : Data signal of doc_mem_3
//        bit 31~0 - doc_mem_3[31:0] (Read/Write)
// 0x84 : Data signal of doc_mem_3
//        bit 31~0 - doc_mem_3[63:32] (Read/Write)
// 0x88 : reserved
// 0x8c : Data signal of doc_mem_4
//        bit 31~0 - doc_mem_4[31:0] (Read/Write)
// 0x90 : Data signal of doc_mem_4
//        bit 31~0 - doc_mem_4[63:32] (Read/Write)
// 0x94 : reserved
// 0x98 : Data signal of doc_mem_5
//        bit 31~0 - doc_mem_5[31:0] (Read/Write)
// 0x9c : Data signal of doc_mem_5
//        bit 31~0 - doc_mem_5[63:32] (Read/Write)
// 0xa0 : reserved
// 0xa4 : Data signal of doc_mem_6
//        bit 31~0 - doc_mem_6[31:0] (Read/Write)
// 0xa8 : Data signal of doc_mem_6
//        bit 31~0 - doc_mem_6[63:32] (Read/Write)
// 0xac : reserved
// 0xb0 : Data signal of doc_mem_7
//        bit 31~0 - doc_mem_7[31:0] (Read/Write)
// 0xb4 : Data signal of doc_mem_7
//        bit 31~0 - doc_mem_7[63:32] (Read/Write)
// 0xb8 : reserved
// 0xbc : Data signal of topk_id_mem_0
//        bit 31~0 - topk_id_mem_0[31:0] (Read/Write)
// 0xc0 : Data signal of topk_id_mem_0
//        bit 31~0 - topk_id_mem_0[63:32] (Read/Write)
// 0xc4 : reserved
// 0xc8 : Data signal of topk_id_mem_1
//        bit 31~0 - topk_id_mem_1[31:0] (Read/Write)
// 0xcc : Data signal of topk_id_mem_1
//        bit 31~0 - topk_id_mem_1[63:32] (Read/Write)
// 0xd0 : reserved
// (SC = Self Clear, COR = Clear on Read, TOW = Toggle on Write, COH = Clear on Handshake)

//------------------------Parameter----------------------
localparam
    ADDR_AP_CTRL                   = 8'h00,
    ADDR_GIE                       = 8'h04,
    ADDR_IER                       = 8'h08,
    ADDR_ISR                       = 8'h0c,
    ADDR_L_DATA_0                  = 8'h10,
    ADDR_L_CTRL                    = 8'h14,
    ADDR_L_DOC_TOTAL_DATA_0        = 8'h18,
    ADDR_L_DOC_TOTAL_CTRL          = 8'h1c,
    ADDR_DF_BUFFER_0_DATA_0        = 8'h20,
    ADDR_DF_BUFFER_0_DATA_1        = 8'h24,
    ADDR_DF_BUFFER_0_CTRL          = 8'h28,
    ADDR_DF_BUFFER_1_DATA_0        = 8'h2c,
    ADDR_DF_BUFFER_1_DATA_1        = 8'h30,
    ADDR_DF_BUFFER_1_CTRL          = 8'h34,
    ADDR_QUERY_BITMAP_MEM_0_DATA_0 = 8'h38,
    ADDR_QUERY_BITMAP_MEM_0_DATA_1 = 8'h3c,
    ADDR_QUERY_BITMAP_MEM_0_CTRL   = 8'h40,
    ADDR_QUERY_BITMAP_MEM_1_DATA_0 = 12'h100,
    ADDR_QUERY_BITMAP_MEM_1_DATA_1 = 12'h104,
    ADDR_QUERY_BITMAP_MEM_1_CTRL   = 8'h4c,
    ADDR_INST_MEM_DATA_0           = 8'hd4,
    ADDR_INST_MEM_DATA_1           = 8'hd8,
    ADDR_INST_MEM_CTRL             = 8'hdc,
    ADDR_DOC_MEM_0_DATA_0          = 12'h108,
    ADDR_DOC_MEM_0_DATA_1          = 12'h10c,
    ADDR_DOC_MEM_0_CTRL            = 8'h64,
    ADDR_DOC_MEM_1_DATA_0          = 8'he0,
    ADDR_DOC_MEM_1_DATA_1          = 8'he4,
    ADDR_DOC_MEM_1_CTRL            = 8'he8,
    ADDR_DOC_MEM_2_DATA_0          = 12'h110,
    ADDR_DOC_MEM_2_DATA_1          = 12'h114,
    ADDR_DOC_MEM_2_CTRL            = 8'h7c,
    ADDR_DOC_MEM_3_DATA_0          = 12'h118,
    ADDR_DOC_MEM_3_DATA_1          = 12'h11c,
    ADDR_DOC_MEM_3_CTRL            = 8'h88,
    ADDR_DOC_MEM_4_DATA_0          = 12'h120,
    ADDR_DOC_MEM_4_DATA_1          = 12'h124,
    ADDR_DOC_MEM_4_CTRL            = 8'h94,
    ADDR_DOC_MEM_5_DATA_0          = 8'hec,
    ADDR_DOC_MEM_5_DATA_1          = 8'hf0,
    ADDR_DOC_MEM_5_CTRL            = 8'hf4,
    ADDR_DOC_MEM_6_DATA_0          = 12'h128,
    ADDR_DOC_MEM_6_DATA_1          = 12'h12c,
    ADDR_DOC_MEM_6_CTRL            = 8'hac,
    ADDR_DOC_MEM_7_DATA_0          = 12'h130,
    ADDR_DOC_MEM_7_DATA_1          = 12'h134,
    ADDR_DOC_MEM_7_CTRL            = 8'hb8,
    ADDR_TOPK_ID_MEM_0_DATA_0      = 8'hbc,
    ADDR_TOPK_ID_MEM_0_DATA_1      = 8'hc0,
    ADDR_TOPK_ID_MEM_0_CTRL        = 8'hc4,
    ADDR_TOPK_ID_MEM_1_DATA_0      = 8'hc8,
    ADDR_TOPK_ID_MEM_1_DATA_1      = 8'hcc,
    ADDR_TOPK_ID_MEM_1_CTRL        = 8'hd0,
    WRIDLE                         = 2'd0,
    WRDATA                         = 2'd1,
    WRRESP                         = 2'd2,
    WRRESET                        = 2'd3,
    RDIDLE                         = 2'd0,
    RDDATA                         = 2'd1,
    RDRESET                        = 2'd2,
    ADDR_BITS                = 12;

//------------------------Local signal-------------------
    reg  [1:0]                    wstate = WRRESET;
    reg  [1:0]                    wnext;
    reg  [ADDR_BITS-1:0]          waddr;
    wire [C_S_AXI_DATA_WIDTH-1:0] wmask;
    wire                          aw_hs;
    wire                          w_hs;
    reg  [1:0]                    rstate = RDRESET;
    reg  [1:0]                    rnext;
    reg  [C_S_AXI_DATA_WIDTH-1:0] rdata;
    wire                          ar_hs;
    wire [ADDR_BITS-1:0]          raddr;
    // internal registers
    reg                           int_ap_idle = 1'b0;
    reg                           int_ap_ready = 1'b0;
    wire                          task_ap_ready;
    reg                           int_ap_done = 1'b0;
    wire                          task_ap_done;
    reg                           int_task_ap_done = 1'b0;
    reg                           int_ap_start = 1'b0;
    reg                           int_interrupt = 1'b0;
    reg                           int_auto_restart = 1'b0;
    reg                           auto_restart_status = 1'b0;
    wire                          auto_restart_done;
    reg                           int_gie = 1'b0;
    reg                           int_ier = 1'b0;
    reg                           int_isr = 1'b0;
    reg  [31:0]                   int_L = 'b0;
    reg  [31:0]                   int_L_doc_total = 'b0;
    reg  [63:0]                   int_df_buffer_0 = 'b0;
    reg  [63:0]                   int_df_buffer_1 = 'b0;
    reg  [63:0]                   int_query_bitmap_mem_0 = 'b0;
    reg  [63:0]                   int_query_bitmap_mem_1 = 'b0;
    reg  [63:0]                   int_inst_mem = 'b0;
    reg  [63:0]                   int_doc_mem_0 = 'b0;
    reg  [63:0]                   int_doc_mem_1 = 'b0;
    reg  [63:0]                   int_doc_mem_2 = 'b0;
    reg  [63:0]                   int_doc_mem_3 = 'b0;
    reg  [63:0]                   int_doc_mem_4 = 'b0;
    reg  [63:0]                   int_doc_mem_5 = 'b0;
    reg  [63:0]                   int_doc_mem_6 = 'b0;
    reg  [63:0]                   int_doc_mem_7 = 'b0;
    reg  [63:0]                   int_topk_id_mem_0 = 'b0;
    reg  [63:0]                   int_topk_id_mem_1 = 'b0;

//------------------------Instantiation------------------


//------------------------AXI write fsm------------------
assign AWREADY = (wstate == WRIDLE);
assign WREADY  = (wstate == WRDATA);
assign BVALID  = (wstate == WRRESP);
assign BRESP   = 2'b00;  // OKAY
assign wmask   = { {8{WSTRB[3]}}, {8{WSTRB[2]}}, {8{WSTRB[1]}}, {8{WSTRB[0]}} };
assign aw_hs   = AWVALID & AWREADY;
assign w_hs    = WVALID & WREADY;

// wstate
always @(posedge ACLK) begin
    if (ARESET)
        wstate <= WRRESET;
    else if (ACLK_EN)
        wstate <= wnext;
end

// wnext
always @(*) begin
    case (wstate)
        WRIDLE:
            if (AWVALID)
                wnext = WRDATA;
            else
                wnext = WRIDLE;
        WRDATA:
            if (WVALID)
                wnext = WRRESP;
            else
                wnext = WRDATA;
        WRRESP:
            if (BREADY & BVALID)
                wnext = WRIDLE;
            else
                wnext = WRRESP;
        default:
            wnext = WRIDLE;
    endcase
end

// waddr
always @(posedge ACLK) begin
    if (ACLK_EN) begin
        if (aw_hs)
            waddr <= {AWADDR[ADDR_BITS-1:2], {2{1'b0}}};
    end
end

//------------------------AXI read fsm-------------------
assign ARREADY = (rstate == RDIDLE);
assign RDATA   = rdata;
assign RRESP   = 2'b00;  // OKAY
assign RVALID  = (rstate == RDDATA);
assign ar_hs   = ARVALID & ARREADY;
assign raddr   = ARADDR[ADDR_BITS-1:0];

// rstate
always @(posedge ACLK) begin
    if (ARESET)
        rstate <= RDRESET;
    else if (ACLK_EN)
        rstate <= rnext;
end

// rnext
always @(*) begin
    case (rstate)
        RDIDLE:
            if (ARVALID)
                rnext = RDDATA;
            else
                rnext = RDIDLE;
        RDDATA:
            if (RREADY & RVALID)
                rnext = RDIDLE;
            else
                rnext = RDDATA;
        default:
            rnext = RDIDLE;
    endcase
end

// rdata
always @(posedge ACLK) begin
    if (ACLK_EN) begin
        if (ar_hs) begin
            rdata <= 'b0;
            case (raddr)
                ADDR_AP_CTRL: begin
                    rdata[0] <= int_ap_start;
                    rdata[1] <= int_task_ap_done;
                    rdata[2] <= int_ap_idle;
                    rdata[3] <= int_ap_ready;
                    rdata[7] <= int_auto_restart;
                    rdata[9] <= int_interrupt;
                end
                ADDR_GIE: begin
                    rdata <= int_gie;
                end
                ADDR_IER: begin
                    rdata <= int_ier;
                end
                ADDR_ISR: begin
                    rdata <= int_isr;
                end
                ADDR_L_DATA_0: begin
                    rdata <= int_L[31:0];
                end
                ADDR_L_DOC_TOTAL_DATA_0: begin
                    rdata <= int_L_doc_total[31:0];
                end
                ADDR_DF_BUFFER_0_DATA_0: begin
                    rdata <= int_df_buffer_0[31:0];
                end
                ADDR_DF_BUFFER_0_DATA_1: begin
                    rdata <= int_df_buffer_0[63:32];
                end
                ADDR_DF_BUFFER_1_DATA_0: begin
                    rdata <= int_df_buffer_1[31:0];
                end
                ADDR_DF_BUFFER_1_DATA_1: begin
                    rdata <= int_df_buffer_1[63:32];
                end
                ADDR_QUERY_BITMAP_MEM_0_DATA_0: begin
                    rdata <= int_query_bitmap_mem_0[31:0];
                end
                ADDR_QUERY_BITMAP_MEM_0_DATA_1: begin
                    rdata <= int_query_bitmap_mem_0[63:32];
                end
                ADDR_QUERY_BITMAP_MEM_1_DATA_0: begin
                    rdata <= int_query_bitmap_mem_1[31:0];
                end
                ADDR_QUERY_BITMAP_MEM_1_DATA_1: begin
                    rdata <= int_query_bitmap_mem_1[63:32];
                end
                ADDR_INST_MEM_DATA_0: begin
                    rdata <= int_inst_mem[31:0];
                end
                ADDR_INST_MEM_DATA_1: begin
                    rdata <= int_inst_mem[63:32];
                end
                ADDR_DOC_MEM_0_DATA_0: begin
                    rdata <= int_doc_mem_0[31:0];
                end
                ADDR_DOC_MEM_0_DATA_1: begin
                    rdata <= int_doc_mem_0[63:32];
                end
                ADDR_DOC_MEM_1_DATA_0: begin
                    rdata <= int_doc_mem_1[31:0];
                end
                ADDR_DOC_MEM_1_DATA_1: begin
                    rdata <= int_doc_mem_1[63:32];
                end
                ADDR_DOC_MEM_2_DATA_0: begin
                    rdata <= int_doc_mem_2[31:0];
                end
                ADDR_DOC_MEM_2_DATA_1: begin
                    rdata <= int_doc_mem_2[63:32];
                end
                ADDR_DOC_MEM_3_DATA_0: begin
                    rdata <= int_doc_mem_3[31:0];
                end
                ADDR_DOC_MEM_3_DATA_1: begin
                    rdata <= int_doc_mem_3[63:32];
                end
                ADDR_DOC_MEM_4_DATA_0: begin
                    rdata <= int_doc_mem_4[31:0];
                end
                ADDR_DOC_MEM_4_DATA_1: begin
                    rdata <= int_doc_mem_4[63:32];
                end
                ADDR_DOC_MEM_5_DATA_0: begin
                    rdata <= int_doc_mem_5[31:0];
                end
                ADDR_DOC_MEM_5_DATA_1: begin
                    rdata <= int_doc_mem_5[63:32];
                end
                ADDR_DOC_MEM_6_DATA_0: begin
                    rdata <= int_doc_mem_6[31:0];
                end
                ADDR_DOC_MEM_6_DATA_1: begin
                    rdata <= int_doc_mem_6[63:32];
                end
                ADDR_DOC_MEM_7_DATA_0: begin
                    rdata <= int_doc_mem_7[31:0];
                end
                ADDR_DOC_MEM_7_DATA_1: begin
                    rdata <= int_doc_mem_7[63:32];
                end
                ADDR_TOPK_ID_MEM_0_DATA_0: begin
                    rdata <= int_topk_id_mem_0[31:0];
                end
                ADDR_TOPK_ID_MEM_0_DATA_1: begin
                    rdata <= int_topk_id_mem_0[63:32];
                end
                ADDR_TOPK_ID_MEM_1_DATA_0: begin
                    rdata <= int_topk_id_mem_1[31:0];
                end
                ADDR_TOPK_ID_MEM_1_DATA_1: begin
                    rdata <= int_topk_id_mem_1[63:32];
                end
            endcase
        end
    end
end


//------------------------Register logic-----------------
assign interrupt          = int_interrupt;
assign ap_start           = int_ap_start;
assign task_ap_done       = (ap_done && !auto_restart_status) || auto_restart_done;
assign task_ap_ready      = ap_ready && !int_auto_restart;
assign auto_restart_done  = auto_restart_status && (ap_idle && !int_ap_idle);
assign L                  = int_L;
assign L_doc_total        = int_L_doc_total;
assign df_buffer_0        = int_df_buffer_0;
assign df_buffer_1        = int_df_buffer_1;
assign query_bitmap_mem_0 = int_query_bitmap_mem_0;
assign query_bitmap_mem_1 = int_query_bitmap_mem_1;
assign inst_mem           = int_inst_mem;
assign doc_mem_0          = int_doc_mem_0;
assign doc_mem_1          = int_doc_mem_1;
assign doc_mem_2          = int_doc_mem_2;
assign doc_mem_3          = int_doc_mem_3;
assign doc_mem_4          = int_doc_mem_4;
assign doc_mem_5          = int_doc_mem_5;
assign doc_mem_6          = int_doc_mem_6;
assign doc_mem_7          = int_doc_mem_7;
assign topk_id_mem_0      = int_topk_id_mem_0;
assign topk_id_mem_1      = int_topk_id_mem_1;
// int_interrupt
always @(posedge ACLK) begin
    if (ARESET)
        int_interrupt <= 1'b0;
    else if (ACLK_EN) begin
        if (int_gie && (|int_isr))
            int_interrupt <= 1'b1;
        else
            int_interrupt <= 1'b0;
    end
end

// int_ap_start
always @(posedge ACLK) begin
    if (ARESET)
        int_ap_start <= 1'b0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_AP_CTRL && WSTRB[0] && WDATA[0])
            int_ap_start <= 1'b1;
        else if (ap_done & int_auto_restart)
            int_ap_start <= 1'b1; // auto restart
        else
            int_ap_start <= 1'b0; // self clear
    end
end

// int_ap_done
always @(posedge ACLK) begin
    if (ARESET)
        int_ap_done <= 1'b0;
    else if (ACLK_EN) begin
            int_ap_done <= ap_done;
    end
end

// int_task_ap_done
always @(posedge ACLK) begin
    if (ARESET)
        int_task_ap_done <= 1'b0;
    else if (ACLK_EN) begin
        if (task_ap_done)
            int_task_ap_done <= 1'b1;
        else if (ar_hs && raddr == ADDR_AP_CTRL)
            int_task_ap_done <= 1'b0; // clear on read
    end
end

// int_ap_idle
always @(posedge ACLK) begin
    if (ARESET)
        int_ap_idle <= 1'b0;
    else if (ACLK_EN) begin
            int_ap_idle <= ap_idle;
    end
end

// int_ap_ready
always @(posedge ACLK) begin
    if (ARESET)
        int_ap_ready <= 1'b0;
    else if (ACLK_EN) begin
        if (task_ap_ready)
            int_ap_ready <= 1'b1;
        else if (ar_hs && raddr == ADDR_AP_CTRL)
            int_ap_ready <= 1'b0;
    end
end

// int_auto_restart
always @(posedge ACLK) begin
    if (ARESET)
        int_auto_restart <= 1'b0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_AP_CTRL && WSTRB[0])
            int_auto_restart <= WDATA[7];
    end
end

// auto_restart_status
always @(posedge ACLK) begin
    if (ARESET)
        auto_restart_status <= 1'b0;
    else if (ACLK_EN) begin
        if (int_auto_restart)
            auto_restart_status <= 1'b1;
        else if (ap_idle)
            auto_restart_status <= 1'b0;
    end
end

// int_gie
always @(posedge ACLK) begin
    if (ARESET)
        int_gie <= 1'b0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_GIE && WSTRB[0])
            int_gie <= WDATA[0];
    end
end

// int_ier
always @(posedge ACLK) begin
    if (ARESET)
        int_ier <= 1'b0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_IER && WSTRB[0])
            int_ier <= WDATA[0];
    end
end

// int_isr
always @(posedge ACLK) begin
    if (ARESET)
        int_isr <= 1'b0;
    else if (ACLK_EN) begin
        if (int_ier & ap_done)
            int_isr <= 1'b1;
        else if (w_hs && waddr == ADDR_ISR && WSTRB[0])
            int_isr <= int_isr ^ WDATA[0]; // toggle on write
    end
end

// int_L[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_L[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_L_DATA_0)
            int_L[31:0] <= (WDATA[31:0] & wmask) | (int_L[31:0] & ~wmask);
    end
end

// int_L_doc_total[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_L_doc_total[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_L_DOC_TOTAL_DATA_0)
            int_L_doc_total[31:0] <= (WDATA[31:0] & wmask) | (int_L_doc_total[31:0] & ~wmask);
    end
end

// int_df_buffer_0[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_df_buffer_0[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DF_BUFFER_0_DATA_0)
            int_df_buffer_0[31:0] <= (WDATA[31:0] & wmask) | (int_df_buffer_0[31:0] & ~wmask);
    end
end

// int_df_buffer_0[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_df_buffer_0[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DF_BUFFER_0_DATA_1)
            int_df_buffer_0[63:32] <= (WDATA[31:0] & wmask) | (int_df_buffer_0[63:32] & ~wmask);
    end
end

// int_df_buffer_1[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_df_buffer_1[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DF_BUFFER_1_DATA_0)
            int_df_buffer_1[31:0] <= (WDATA[31:0] & wmask) | (int_df_buffer_1[31:0] & ~wmask);
    end
end

// int_df_buffer_1[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_df_buffer_1[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DF_BUFFER_1_DATA_1)
            int_df_buffer_1[63:32] <= (WDATA[31:0] & wmask) | (int_df_buffer_1[63:32] & ~wmask);
    end
end

// int_query_bitmap_mem_0[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_query_bitmap_mem_0[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_QUERY_BITMAP_MEM_0_DATA_0)
            int_query_bitmap_mem_0[31:0] <= (WDATA[31:0] & wmask) | (int_query_bitmap_mem_0[31:0] & ~wmask);
    end
end

// int_query_bitmap_mem_0[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_query_bitmap_mem_0[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_QUERY_BITMAP_MEM_0_DATA_1)
            int_query_bitmap_mem_0[63:32] <= (WDATA[31:0] & wmask) | (int_query_bitmap_mem_0[63:32] & ~wmask);
    end
end

// int_query_bitmap_mem_1[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_query_bitmap_mem_1[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_QUERY_BITMAP_MEM_1_DATA_0)
            int_query_bitmap_mem_1[31:0] <= (WDATA[31:0] & wmask) | (int_query_bitmap_mem_1[31:0] & ~wmask);
    end
end

// int_query_bitmap_mem_1[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_query_bitmap_mem_1[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_QUERY_BITMAP_MEM_1_DATA_1)
            int_query_bitmap_mem_1[63:32] <= (WDATA[31:0] & wmask) | (int_query_bitmap_mem_1[63:32] & ~wmask);
    end
end

// int_inst_mem[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_inst_mem[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_INST_MEM_DATA_0)
            int_inst_mem[31:0] <= (WDATA[31:0] & wmask) | (int_inst_mem[31:0] & ~wmask);
    end
end

// int_inst_mem[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_inst_mem[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_INST_MEM_DATA_1)
            int_inst_mem[63:32] <= (WDATA[31:0] & wmask) | (int_inst_mem[63:32] & ~wmask);
    end
end

// int_doc_mem_0[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_0[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_0_DATA_0)
            int_doc_mem_0[31:0] <= (WDATA[31:0] & wmask) | (int_doc_mem_0[31:0] & ~wmask);
    end
end

// int_doc_mem_0[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_0[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_0_DATA_1)
            int_doc_mem_0[63:32] <= (WDATA[31:0] & wmask) | (int_doc_mem_0[63:32] & ~wmask);
    end
end

// int_doc_mem_1[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_1[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_1_DATA_0)
            int_doc_mem_1[31:0] <= (WDATA[31:0] & wmask) | (int_doc_mem_1[31:0] & ~wmask);
    end
end

// int_doc_mem_1[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_1[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_1_DATA_1)
            int_doc_mem_1[63:32] <= (WDATA[31:0] & wmask) | (int_doc_mem_1[63:32] & ~wmask);
    end
end

// int_doc_mem_2[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_2[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_2_DATA_0)
            int_doc_mem_2[31:0] <= (WDATA[31:0] & wmask) | (int_doc_mem_2[31:0] & ~wmask);
    end
end

// int_doc_mem_2[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_2[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_2_DATA_1)
            int_doc_mem_2[63:32] <= (WDATA[31:0] & wmask) | (int_doc_mem_2[63:32] & ~wmask);
    end
end

// int_doc_mem_3[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_3[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_3_DATA_0)
            int_doc_mem_3[31:0] <= (WDATA[31:0] & wmask) | (int_doc_mem_3[31:0] & ~wmask);
    end
end

// int_doc_mem_3[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_3[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_3_DATA_1)
            int_doc_mem_3[63:32] <= (WDATA[31:0] & wmask) | (int_doc_mem_3[63:32] & ~wmask);
    end
end

// int_doc_mem_4[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_4[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_4_DATA_0)
            int_doc_mem_4[31:0] <= (WDATA[31:0] & wmask) | (int_doc_mem_4[31:0] & ~wmask);
    end
end

// int_doc_mem_4[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_4[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_4_DATA_1)
            int_doc_mem_4[63:32] <= (WDATA[31:0] & wmask) | (int_doc_mem_4[63:32] & ~wmask);
    end
end

// int_doc_mem_5[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_5[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_5_DATA_0)
            int_doc_mem_5[31:0] <= (WDATA[31:0] & wmask) | (int_doc_mem_5[31:0] & ~wmask);
    end
end

// int_doc_mem_5[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_5[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_5_DATA_1)
            int_doc_mem_5[63:32] <= (WDATA[31:0] & wmask) | (int_doc_mem_5[63:32] & ~wmask);
    end
end

// int_doc_mem_6[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_6[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_6_DATA_0)
            int_doc_mem_6[31:0] <= (WDATA[31:0] & wmask) | (int_doc_mem_6[31:0] & ~wmask);
    end
end

// int_doc_mem_6[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_6[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_6_DATA_1)
            int_doc_mem_6[63:32] <= (WDATA[31:0] & wmask) | (int_doc_mem_6[63:32] & ~wmask);
    end
end

// int_doc_mem_7[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_7[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_7_DATA_0)
            int_doc_mem_7[31:0] <= (WDATA[31:0] & wmask) | (int_doc_mem_7[31:0] & ~wmask);
    end
end

// int_doc_mem_7[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_doc_mem_7[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_DOC_MEM_7_DATA_1)
            int_doc_mem_7[63:32] <= (WDATA[31:0] & wmask) | (int_doc_mem_7[63:32] & ~wmask);
    end
end

// int_topk_id_mem_0[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_topk_id_mem_0[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_TOPK_ID_MEM_0_DATA_0)
            int_topk_id_mem_0[31:0] <= (WDATA[31:0] & wmask) | (int_topk_id_mem_0[31:0] & ~wmask);
    end
end

// int_topk_id_mem_0[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_topk_id_mem_0[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_TOPK_ID_MEM_0_DATA_1)
            int_topk_id_mem_0[63:32] <= (WDATA[31:0] & wmask) | (int_topk_id_mem_0[63:32] & ~wmask);
    end
end

// int_topk_id_mem_1[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_topk_id_mem_1[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_TOPK_ID_MEM_1_DATA_0)
            int_topk_id_mem_1[31:0] <= (WDATA[31:0] & wmask) | (int_topk_id_mem_1[31:0] & ~wmask);
    end
end

// int_topk_id_mem_1[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_topk_id_mem_1[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_TOPK_ID_MEM_1_DATA_1)
            int_topk_id_mem_1[63:32] <= (WDATA[31:0] & wmask) | (int_topk_id_mem_1[63:32] & ~wmask);
    end
end

//synthesis translate_off
always @(posedge ACLK) begin
    if (ACLK_EN) begin
        if (int_gie & ~int_isr & int_ier & ap_done)
            $display ("// Interrupt Monitor : interrupt for ap_done detected @ \"%0t\"", $time);
    end
end
//synthesis translate_on

//------------------------Memory logic-------------------

endmodule
