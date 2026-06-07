`timescale 1ns/1ps

module axi_mem_256 #(
    parameter integer DEPTH = 1024
) (
    input  wire        clk,
    input  wire        rst_n,

    input  wire [63:0] araddr,
    input  wire [1:0]  arburst,
    input  wire [3:0]  arcache,
    input  wire [0:0]  arid,
    input  wire [7:0]  arlen,
    input  wire        arlock,
    input  wire [2:0]  arprot,
    input  wire [3:0]  arqos,
    output wire        arready,
    input  wire [2:0]  arsize,
    input  wire        arvalid,

    input  wire [63:0] awaddr,
    input  wire [1:0]  awburst,
    input  wire [3:0]  awcache,
    input  wire [0:0]  awid,
    input  wire [7:0]  awlen,
    input  wire        awlock,
    input  wire [2:0]  awprot,
    input  wire [3:0]  awqos,
    output wire        awready,
    input  wire [2:0]  awsize,
    input  wire        awvalid,

    output wire [0:0]  bid,
    input  wire        bready,
    output wire [1:0]  bresp,
    output reg         bvalid,

    output reg [255:0] rdata,
    output wire [0:0]  rid,
    output reg         rlast,
    input  wire        rready,
    output wire [1:0]  rresp,
    output reg         rvalid,

    input  wire [255:0] wdata,
    input  wire         wlast,
    output wire         wready,
    input  wire [31:0]  wstrb,
    input  wire         wvalid
);

reg [255:0] mem [0:DEPTH-1];

reg        rd_active;
reg [31:0] rd_index;
reg [8:0]  rd_left;

reg        wr_active;
reg [31:0] wr_index;
reg [8:0]  wr_left;
integer    byte_i;

assign arready = !rd_active;
assign awready = !wr_active && !bvalid;
assign wready = wr_active;
assign rid = 1'b0;
assign rresp = 2'b00;
assign bid = 1'b0;
assign bresp = 2'b00;

always @(posedge clk) begin
    if (!rst_n) begin
        rd_active <= 1'b0;
        rd_index <= 32'd0;
        rd_left <= 9'd0;
        rvalid <= 1'b0;
        rlast <= 1'b0;
        rdata <= 256'd0;
    end else begin
        if (rvalid && rready) begin
            if (rd_left == 9'd0) begin
                rd_active <= 1'b0;
                rvalid <= 1'b0;
                rlast <= 1'b0;
            end else begin
                rd_index <= rd_index + 32'd1;
                rd_left <= rd_left - 9'd1;
                rdata <= mem[rd_index + 32'd1];
                rlast <= (rd_left == 9'd1);
            end
        end

        if (!rd_active && arvalid && arready) begin
            if (arsize != 3'd5) begin
                $display("ERROR: unsupported ARSIZE %0d at %0t", arsize, $time);
                $finish;
            end
            rd_active <= 1'b1;
            rd_index <= araddr[63:5];
            rd_left <= {1'b0, arlen};
            rdata <= mem[araddr[63:5]];
            rvalid <= 1'b1;
            rlast <= (arlen == 8'd0);
        end
    end
end

always @(posedge clk) begin
    if (!rst_n) begin
        wr_active <= 1'b0;
        wr_index <= 32'd0;
        wr_left <= 9'd0;
        bvalid <= 1'b0;
    end else begin
        if (!wr_active && awvalid && awready) begin
            if (awsize != 3'd5) begin
                $display("ERROR: unsupported AWSIZE %0d at %0t", awsize, $time);
                $finish;
            end
            wr_active <= 1'b1;
            wr_index <= awaddr[63:5];
            wr_left <= {1'b0, awlen};
        end

        if (wr_active && wvalid && wready) begin
            for (byte_i = 0; byte_i < 32; byte_i = byte_i + 1) begin
                if (wstrb[byte_i]) begin
                    mem[wr_index][byte_i*8 +: 8] <= wdata[byte_i*8 +: 8];
                end
            end
            if (wlast || wr_left == 9'd0) begin
                wr_active <= 1'b0;
                bvalid <= 1'b1;
            end else begin
                wr_index <= wr_index + 32'd1;
                wr_left <= wr_left - 9'd1;
            end
        end

        if (bvalid && bready) begin
            bvalid <= 1'b0;
        end
    end
end

wire _unused = &{1'b0, arburst, arcache, arid, arlock, arprot, arqos,
                 awburst, awcache, awid, awlock, awprot, awqos, 1'b0};

endmodule

module tb_vecadd;

localparam integer N_BEATS = 8;
localparam integer CLK_HALF = 5;

reg ap_clk = 1'b0;
reg ap_rst_n = 1'b0;

always #CLK_HALF ap_clk = ~ap_clk;

reg         s_axi_control_AWVALID = 1'b0;
wire        s_axi_control_AWREADY;
reg  [5:0]  s_axi_control_AWADDR = 6'd0;
reg         s_axi_control_WVALID = 1'b0;
wire        s_axi_control_WREADY;
reg  [31:0] s_axi_control_WDATA = 32'd0;
reg  [3:0]  s_axi_control_WSTRB = 4'd0;
reg         s_axi_control_ARVALID = 1'b0;
wire        s_axi_control_ARREADY;
reg  [5:0]  s_axi_control_ARADDR = 6'd0;
wire        s_axi_control_RVALID;
reg         s_axi_control_RREADY = 1'b0;
wire [31:0] s_axi_control_RDATA;
wire [1:0]  s_axi_control_RRESP;
wire        s_axi_control_BVALID;
reg         s_axi_control_BREADY = 1'b0;
wire [1:0]  s_axi_control_BRESP;
wire        interrupt;

wire [63:0] m_axi_a_ARADDR;
wire [1:0]  m_axi_a_ARBURST;
wire [3:0]  m_axi_a_ARCACHE;
wire [0:0]  m_axi_a_ARID;
wire [7:0]  m_axi_a_ARLEN;
wire        m_axi_a_ARLOCK;
wire [2:0]  m_axi_a_ARPROT;
wire [3:0]  m_axi_a_ARQOS;
wire        m_axi_a_ARREADY;
wire [2:0]  m_axi_a_ARSIZE;
wire        m_axi_a_ARVALID;
wire [63:0] m_axi_a_AWADDR;
wire [1:0]  m_axi_a_AWBURST;
wire [3:0]  m_axi_a_AWCACHE;
wire [0:0]  m_axi_a_AWID;
wire [7:0]  m_axi_a_AWLEN;
wire        m_axi_a_AWLOCK;
wire [2:0]  m_axi_a_AWPROT;
wire [3:0]  m_axi_a_AWQOS;
wire        m_axi_a_AWREADY;
wire [2:0]  m_axi_a_AWSIZE;
wire        m_axi_a_AWVALID;
wire [0:0]  m_axi_a_BID;
wire        m_axi_a_BREADY;
wire [1:0]  m_axi_a_BRESP;
wire        m_axi_a_BVALID;
wire [255:0] m_axi_a_RDATA;
wire [0:0]  m_axi_a_RID;
wire        m_axi_a_RLAST;
wire        m_axi_a_RREADY;
wire [1:0]  m_axi_a_RRESP;
wire        m_axi_a_RVALID;
wire [255:0] m_axi_a_WDATA;
wire        m_axi_a_WLAST;
wire        m_axi_a_WREADY;
wire [31:0] m_axi_a_WSTRB;
wire        m_axi_a_WVALID;

wire [63:0] m_axi_b_ARADDR;
wire [1:0]  m_axi_b_ARBURST;
wire [3:0]  m_axi_b_ARCACHE;
wire [0:0]  m_axi_b_ARID;
wire [7:0]  m_axi_b_ARLEN;
wire        m_axi_b_ARLOCK;
wire [2:0]  m_axi_b_ARPROT;
wire [3:0]  m_axi_b_ARQOS;
wire        m_axi_b_ARREADY;
wire [2:0]  m_axi_b_ARSIZE;
wire        m_axi_b_ARVALID;
wire [63:0] m_axi_b_AWADDR;
wire [1:0]  m_axi_b_AWBURST;
wire [3:0]  m_axi_b_AWCACHE;
wire [0:0]  m_axi_b_AWID;
wire [7:0]  m_axi_b_AWLEN;
wire        m_axi_b_AWLOCK;
wire [2:0]  m_axi_b_AWPROT;
wire [3:0]  m_axi_b_AWQOS;
wire        m_axi_b_AWREADY;
wire [2:0]  m_axi_b_AWSIZE;
wire        m_axi_b_AWVALID;
wire [0:0]  m_axi_b_BID;
wire        m_axi_b_BREADY;
wire [1:0]  m_axi_b_BRESP;
wire        m_axi_b_BVALID;
wire [255:0] m_axi_b_RDATA;
wire [0:0]  m_axi_b_RID;
wire        m_axi_b_RLAST;
wire        m_axi_b_RREADY;
wire [1:0]  m_axi_b_RRESP;
wire        m_axi_b_RVALID;
wire [255:0] m_axi_b_WDATA;
wire        m_axi_b_WLAST;
wire        m_axi_b_WREADY;
wire [31:0] m_axi_b_WSTRB;
wire        m_axi_b_WVALID;

wire [63:0] m_axi_c_ARADDR;
wire [1:0]  m_axi_c_ARBURST;
wire [3:0]  m_axi_c_ARCACHE;
wire [0:0]  m_axi_c_ARID;
wire [7:0]  m_axi_c_ARLEN;
wire        m_axi_c_ARLOCK;
wire [2:0]  m_axi_c_ARPROT;
wire [3:0]  m_axi_c_ARQOS;
wire        m_axi_c_ARREADY;
wire [2:0]  m_axi_c_ARSIZE;
wire        m_axi_c_ARVALID;
wire [63:0] m_axi_c_AWADDR;
wire [1:0]  m_axi_c_AWBURST;
wire [3:0]  m_axi_c_AWCACHE;
wire [0:0]  m_axi_c_AWID;
wire [7:0]  m_axi_c_AWLEN;
wire        m_axi_c_AWLOCK;
wire [2:0]  m_axi_c_AWPROT;
wire [3:0]  m_axi_c_AWQOS;
wire        m_axi_c_AWREADY;
wire [2:0]  m_axi_c_AWSIZE;
wire        m_axi_c_AWVALID;
wire [0:0]  m_axi_c_BID;
wire        m_axi_c_BREADY;
wire [1:0]  m_axi_c_BRESP;
wire        m_axi_c_BVALID;
wire [255:0] m_axi_c_RDATA;
wire [0:0]  m_axi_c_RID;
wire        m_axi_c_RLAST;
wire        m_axi_c_RREADY;
wire [1:0]  m_axi_c_RRESP;
wire        m_axi_c_RVALID;
wire [255:0] m_axi_c_WDATA;
wire        m_axi_c_WLAST;
wire        m_axi_c_WREADY;
wire [31:0] m_axi_c_WSTRB;
wire        m_axi_c_WVALID;

VecAdd dut (.*);

axi_mem_256 mem_a (
    .clk(ap_clk), .rst_n(ap_rst_n),
    .araddr(m_axi_a_ARADDR), .arburst(m_axi_a_ARBURST), .arcache(m_axi_a_ARCACHE),
    .arid(m_axi_a_ARID), .arlen(m_axi_a_ARLEN), .arlock(m_axi_a_ARLOCK),
    .arprot(m_axi_a_ARPROT), .arqos(m_axi_a_ARQOS), .arready(m_axi_a_ARREADY),
    .arsize(m_axi_a_ARSIZE), .arvalid(m_axi_a_ARVALID),
    .awaddr(m_axi_a_AWADDR), .awburst(m_axi_a_AWBURST), .awcache(m_axi_a_AWCACHE),
    .awid(m_axi_a_AWID), .awlen(m_axi_a_AWLEN), .awlock(m_axi_a_AWLOCK),
    .awprot(m_axi_a_AWPROT), .awqos(m_axi_a_AWQOS), .awready(m_axi_a_AWREADY),
    .awsize(m_axi_a_AWSIZE), .awvalid(m_axi_a_AWVALID),
    .bid(m_axi_a_BID), .bready(m_axi_a_BREADY), .bresp(m_axi_a_BRESP), .bvalid(m_axi_a_BVALID),
    .rdata(m_axi_a_RDATA), .rid(m_axi_a_RID), .rlast(m_axi_a_RLAST),
    .rready(m_axi_a_RREADY), .rresp(m_axi_a_RRESP), .rvalid(m_axi_a_RVALID),
    .wdata(m_axi_a_WDATA), .wlast(m_axi_a_WLAST), .wready(m_axi_a_WREADY),
    .wstrb(m_axi_a_WSTRB), .wvalid(m_axi_a_WVALID)
);

axi_mem_256 mem_b (
    .clk(ap_clk), .rst_n(ap_rst_n),
    .araddr(m_axi_b_ARADDR), .arburst(m_axi_b_ARBURST), .arcache(m_axi_b_ARCACHE),
    .arid(m_axi_b_ARID), .arlen(m_axi_b_ARLEN), .arlock(m_axi_b_ARLOCK),
    .arprot(m_axi_b_ARPROT), .arqos(m_axi_b_ARQOS), .arready(m_axi_b_ARREADY),
    .arsize(m_axi_b_ARSIZE), .arvalid(m_axi_b_ARVALID),
    .awaddr(m_axi_b_AWADDR), .awburst(m_axi_b_AWBURST), .awcache(m_axi_b_AWCACHE),
    .awid(m_axi_b_AWID), .awlen(m_axi_b_AWLEN), .awlock(m_axi_b_AWLOCK),
    .awprot(m_axi_b_AWPROT), .awqos(m_axi_b_AWQOS), .awready(m_axi_b_AWREADY),
    .awsize(m_axi_b_AWSIZE), .awvalid(m_axi_b_AWVALID),
    .bid(m_axi_b_BID), .bready(m_axi_b_BREADY), .bresp(m_axi_b_BRESP), .bvalid(m_axi_b_BVALID),
    .rdata(m_axi_b_RDATA), .rid(m_axi_b_RID), .rlast(m_axi_b_RLAST),
    .rready(m_axi_b_RREADY), .rresp(m_axi_b_RRESP), .rvalid(m_axi_b_RVALID),
    .wdata(m_axi_b_WDATA), .wlast(m_axi_b_WLAST), .wready(m_axi_b_WREADY),
    .wstrb(m_axi_b_WSTRB), .wvalid(m_axi_b_WVALID)
);

axi_mem_256 mem_c (
    .clk(ap_clk), .rst_n(ap_rst_n),
    .araddr(m_axi_c_ARADDR), .arburst(m_axi_c_ARBURST), .arcache(m_axi_c_ARCACHE),
    .arid(m_axi_c_ARID), .arlen(m_axi_c_ARLEN), .arlock(m_axi_c_ARLOCK),
    .arprot(m_axi_c_ARPROT), .arqos(m_axi_c_ARQOS), .arready(m_axi_c_ARREADY),
    .arsize(m_axi_c_ARSIZE), .arvalid(m_axi_c_ARVALID),
    .awaddr(m_axi_c_AWADDR), .awburst(m_axi_c_AWBURST), .awcache(m_axi_c_AWCACHE),
    .awid(m_axi_c_AWID), .awlen(m_axi_c_AWLEN), .awlock(m_axi_c_AWLOCK),
    .awprot(m_axi_c_AWPROT), .awqos(m_axi_c_AWQOS), .awready(m_axi_c_AWREADY),
    .awsize(m_axi_c_AWSIZE), .awvalid(m_axi_c_AWVALID),
    .bid(m_axi_c_BID), .bready(m_axi_c_BREADY), .bresp(m_axi_c_BRESP), .bvalid(m_axi_c_BVALID),
    .rdata(m_axi_c_RDATA), .rid(m_axi_c_RID), .rlast(m_axi_c_RLAST),
    .rready(m_axi_c_RREADY), .rresp(m_axi_c_RRESP), .rvalid(m_axi_c_RVALID),
    .wdata(m_axi_c_WDATA), .wlast(m_axi_c_WLAST), .wready(m_axi_c_WREADY),
    .wstrb(m_axi_c_WSTRB), .wvalid(m_axi_c_WVALID)
);

function automatic [31:0] int_to_fp32;
    input integer value;
    integer bit_pos;
    integer i;
    reg [7:0] exp;
    reg [22:0] mant;
    reg [63:0] shifted;
    begin
        if (value == 0) begin
            int_to_fp32 = 32'h0000_0000;
        end else begin
            bit_pos = 0;
            for (i = 31; i >= 0; i = i - 1) begin
                if ((value & (1 << i)) != 0 && bit_pos == 0) begin
                    bit_pos = i;
                end
            end
            exp = 8'd127 + bit_pos[7:0];
            shifted = value;
            if (bit_pos <= 23) begin
                shifted = shifted << (23 - bit_pos);
            end else begin
                shifted = shifted >> (bit_pos - 23);
            end
            mant = shifted[22:0];
            int_to_fp32 = {1'b0, exp, mant};
        end
    end
endfunction

function automatic [255:0] vec_payload;
    input integer beat;
    input integer multiplier;
    integer lane;
    integer value;
    begin
        vec_payload = 256'd0;
        for (lane = 0; lane < 8; lane = lane + 1) begin
            value = (beat * 8 + lane) * multiplier;
            vec_payload[lane*32 +: 32] = int_to_fp32(value);
        end
    end
endfunction

task automatic ctrl_write;
    input [5:0] addr;
    input [31:0] data;
    reg aw_done;
    reg w_done;
    begin
        @(posedge ap_clk);
        s_axi_control_AWADDR <= addr;
        s_axi_control_AWVALID <= 1'b1;
        s_axi_control_WDATA <= data;
        s_axi_control_WSTRB <= 4'hf;
        s_axi_control_WVALID <= 1'b1;
        s_axi_control_BREADY <= 1'b1;
        aw_done = 1'b0;
        w_done = 1'b0;
        while (!aw_done || !w_done) begin
            @(posedge ap_clk);
            if (!aw_done && s_axi_control_AWVALID && s_axi_control_AWREADY) begin
                s_axi_control_AWVALID <= 1'b0;
                aw_done = 1'b1;
            end
            if (!w_done && s_axi_control_WVALID && s_axi_control_WREADY) begin
                s_axi_control_WVALID <= 1'b0;
                s_axi_control_WSTRB <= 4'd0;
                w_done = 1'b1;
            end
        end
        while (!s_axi_control_BVALID) begin
            @(posedge ap_clk);
        end
        @(posedge ap_clk);
        s_axi_control_BREADY <= 1'b0;
    end
endtask

task automatic ctrl_read;
    input [5:0] addr;
    output [31:0] data;
    begin
        @(posedge ap_clk);
        s_axi_control_ARADDR <= addr;
        s_axi_control_ARVALID <= 1'b1;
        s_axi_control_RREADY <= 1'b1;
        while (!(s_axi_control_ARVALID && s_axi_control_ARREADY)) begin
            @(posedge ap_clk);
        end
        @(posedge ap_clk);
        s_axi_control_ARVALID <= 1'b0;
        while (!s_axi_control_RVALID) begin
            @(posedge ap_clk);
        end
        data = s_axi_control_RDATA;
        @(posedge ap_clk);
        s_axi_control_RREADY <= 1'b0;
    end
endtask

integer beat;
integer lane;
integer errors;
integer poll_count;
reg [31:0] ctrl_status;
reg [31:0] expected;
reg [31:0] actual;

initial begin
    for (beat = 0; beat < N_BEATS; beat = beat + 1) begin
        mem_a.mem[beat] = vec_payload(beat, 1);
        mem_b.mem[beat] = vec_payload(beat, 2);
        mem_c.mem[beat] = 256'd0;
    end

    repeat (12) @(posedge ap_clk);
    ap_rst_n <= 1'b1;
    repeat (4) @(posedge ap_clk);

    ctrl_write(6'h10, 32'h0000_0000);
    ctrl_write(6'h14, 32'h0000_0000);
    ctrl_write(6'h1c, 32'h0000_0000);
    ctrl_write(6'h20, 32'h0000_0000);
    ctrl_write(6'h28, 32'h0000_0000);
    ctrl_write(6'h2c, 32'h0000_0000);
    ctrl_write(6'h34, N_BEATS[31:0]);
    ctrl_write(6'h38, 32'h0000_0000);
    ctrl_write(6'h00, 32'h0000_0001);

    poll_count = 0;
    ctrl_status = 32'd0;
    while (ctrl_status[1] != 1'b1 && poll_count < 2000) begin
        ctrl_read(6'h00, ctrl_status);
        poll_count = poll_count + 1;
    end

    if (ctrl_status[1] != 1'b1) begin
        $display("FAIL: timeout waiting for ap_done; last AP_CTRL=0x%08x", ctrl_status);
        $finish;
    end

    errors = 0;
    for (beat = 0; beat < N_BEATS; beat = beat + 1) begin
        for (lane = 0; lane < 8; lane = lane + 1) begin
            expected = int_to_fp32((beat * 8 + lane) * 3);
            actual = mem_c.mem[beat][lane*32 +: 32];
            if (actual !== expected) begin
                $display("ERROR beat=%0d lane=%0d actual=0x%08x expected=0x%08x",
                         beat, lane, actual, expected);
                errors = errors + 1;
            end
        end
    end

    if (errors == 0) begin
        $display("PASS: VecAdd RTL test completed for %0d 256-bit beats", N_BEATS);
    end else begin
        $display("FAIL: %0d mismatches", errors);
    end
    $finish;
end

initial begin
    #200000;
    $display("FAIL: global simulation timeout");
    $finish;
end

endmodule
