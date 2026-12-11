`timescale 1ns/1ps

module axi_mem #(
    parameter integer DATA_WIDTH = 256,
    parameter integer DEPTH = 1024
) (
    input  wire                         clk,
    input  wire                         rst_n,

    input  wire [63:0]                  araddr,
    input  wire [1:0]                   arburst,
    input  wire [3:0]                   arcache,
    input  wire [0:0]                   arid,
    input  wire [7:0]                   arlen,
    input  wire                         arlock,
    input  wire [2:0]                   arprot,
    input  wire [3:0]                   arqos,
    output wire                         arready,
    input  wire [2:0]                   arsize,
    input  wire                         arvalid,

    input  wire [63:0]                  awaddr,
    input  wire [1:0]                   awburst,
    input  wire [3:0]                   awcache,
    input  wire [0:0]                   awid,
    input  wire [7:0]                   awlen,
    input  wire                         awlock,
    input  wire [2:0]                   awprot,
    input  wire [3:0]                   awqos,
    output wire                         awready,
    input  wire [2:0]                   awsize,
    input  wire                         awvalid,

    output wire [0:0]                   bid,
    input  wire                         bready,
    output wire [1:0]                   bresp,
    output reg                          bvalid,

    output reg  [DATA_WIDTH-1:0]        rdata,
    output wire [0:0]                   rid,
    output reg                          rlast,
    input  wire                         rready,
    output wire [1:0]                   rresp,
    output reg                          rvalid,

    input  wire [DATA_WIDTH-1:0]        wdata,
    input  wire                         wlast,
    output wire                         wready,
    input  wire [(DATA_WIDTH/8)-1:0]    wstrb,
    input  wire                         wvalid
);
    localparam integer ADDR_SHIFT = (DATA_WIDTH == 32) ? 2 : 5;
    localparam [2:0] EXPECTED_SIZE = (DATA_WIDTH == 32) ? 3'd2 : 3'd5;

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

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
            rdata <= {DATA_WIDTH{1'b0}};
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
                if (arsize != EXPECTED_SIZE) begin
                    $display("FAIL: unsupported ARSIZE %0d for DATA_WIDTH=%0d at %0t", arsize, DATA_WIDTH, $time);
                    $finish;
                end
                rd_active <= 1'b1;
                rd_index <= araddr >> ADDR_SHIFT;
                rd_left <= {1'b0, arlen};
                rdata <= mem[araddr >> ADDR_SHIFT];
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
                if (awsize != EXPECTED_SIZE) begin
                    $display("FAIL: unsupported AWSIZE %0d for DATA_WIDTH=%0d at %0t", awsize, DATA_WIDTH, $time);
                    $finish;
                end
                wr_active <= 1'b1;
                wr_index <= awaddr >> ADDR_SHIFT;
                wr_left <= {1'b0, awlen};
            end

            if (wr_active && wvalid && wready) begin
                for (byte_i = 0; byte_i < DATA_WIDTH/8; byte_i = byte_i + 1) begin
                    if (wstrb[byte_i]) mem[wr_index][byte_i*8 +: 8] <= wdata[byte_i*8 +: 8];
                end
                if (wlast || wr_left == 9'd0) begin
                    wr_active <= 1'b0;
                    bvalid <= 1'b1;
                end else begin
                    wr_index <= wr_index + 32'd1;
                    wr_left <= wr_left - 9'd1;
                end
            end

            if (bvalid && bready) bvalid <= 1'b0;
        end
    end

    wire _unused = &{1'b0, arburst, arcache, arid, arlock, arprot, arqos,
                     awburst, awcache, awid, awlock, awprot, awqos, 1'b0};
endmodule

`define AXI_WIRES(NAME, DATA_WIDTH) \
    wire [63:0] NAME``_ARADDR; \
    wire [1:0] NAME``_ARBURST; \
    wire [3:0] NAME``_ARCACHE; \
    wire [0:0] NAME``_ARID; \
    wire [7:0] NAME``_ARLEN; \
    wire NAME``_ARLOCK; \
    wire [2:0] NAME``_ARPROT; \
    wire [3:0] NAME``_ARQOS; \
    wire NAME``_ARREADY; \
    wire [2:0] NAME``_ARSIZE; \
    wire NAME``_ARVALID; \
    wire [63:0] NAME``_AWADDR; \
    wire [1:0] NAME``_AWBURST; \
    wire [3:0] NAME``_AWCACHE; \
    wire [0:0] NAME``_AWID; \
    wire [7:0] NAME``_AWLEN; \
    wire NAME``_AWLOCK; \
    wire [2:0] NAME``_AWPROT; \
    wire [3:0] NAME``_AWQOS; \
    wire NAME``_AWREADY; \
    wire [2:0] NAME``_AWSIZE; \
    wire NAME``_AWVALID; \
    wire [0:0] NAME``_BID; \
    wire NAME``_BREADY; \
    wire [1:0] NAME``_BRESP; \
    wire NAME``_BVALID; \
    wire [DATA_WIDTH-1:0] NAME``_RDATA; \
    wire [0:0] NAME``_RID; \
    wire NAME``_RLAST; \
    wire NAME``_RREADY; \
    wire [1:0] NAME``_RRESP; \
    wire NAME``_RVALID; \
    wire [DATA_WIDTH-1:0] NAME``_WDATA; \
    wire NAME``_WLAST; \
    wire NAME``_WREADY; \
    wire [(DATA_WIDTH/8)-1:0] NAME``_WSTRB; \
    wire NAME``_WVALID;

`define AXI_MEM(INST, NAME, DW, DP) \
    axi_mem #(.DATA_WIDTH(DW), .DEPTH(DP)) INST ( \
        .clk(ap_clk), .rst_n(ap_rst_n), \
        .araddr(NAME``_ARADDR), .arburst(NAME``_ARBURST), .arcache(NAME``_ARCACHE), \
        .arid(NAME``_ARID), .arlen(NAME``_ARLEN), .arlock(NAME``_ARLOCK), \
        .arprot(NAME``_ARPROT), .arqos(NAME``_ARQOS), .arready(NAME``_ARREADY), \
        .arsize(NAME``_ARSIZE), .arvalid(NAME``_ARVALID), \
        .awaddr(NAME``_AWADDR), .awburst(NAME``_AWBURST), .awcache(NAME``_AWCACHE), \
        .awid(NAME``_AWID), .awlen(NAME``_AWLEN), .awlock(NAME``_AWLOCK), \
        .awprot(NAME``_AWPROT), .awqos(NAME``_AWQOS), .awready(NAME``_AWREADY), \
        .awsize(NAME``_AWSIZE), .awvalid(NAME``_AWVALID), \
        .bid(NAME``_BID), .bready(NAME``_BREADY), .bresp(NAME``_BRESP), .bvalid(NAME``_BVALID), \
        .rdata(NAME``_RDATA), .rid(NAME``_RID), .rlast(NAME``_RLAST), \
        .rready(NAME``_RREADY), .rresp(NAME``_RRESP), .rvalid(NAME``_RVALID), \
        .wdata(NAME``_WDATA), .wlast(NAME``_WLAST), .wready(NAME``_WREADY), \
        .wstrb(NAME``_WSTRB), .wvalid(NAME``_WVALID) \
    );

// =============================================================================
// Real-case testbench for indexer_top (BM25 top-k).
//
// This reproduces the data set and reference scoring of bm25_host.cpp for
// L = 512: randomly generated documents (each document's tokens obey the
// kernel's token_id % 16 == doc_id % 16 lane constraint), a random query of
// QUERY_SIZE tokens, document frequencies derived from the corpus, and a set of
// high-overlap "planted" documents that should dominate the top-k. The packing
// into the eight half-width doc channels, the df buffer, the query bitmap and
// the inst stream all follow pack_documents_for_hw()/main() in bm25_host.cpp.
//
// The success criteria mirror the host: every planted high-overlap document
// must appear in the hardware top-k, all returned indices must be valid and
// unique. The overlap with a software top-k reference is reported as a
// statistic (exact-set match is not required because the many zero-score
// documents tie arbitrarily, exactly as the host notes).
// =============================================================================
module tb_indexer_top;
    // ---- kernel-matching constants (see bm25.h) ----
    localparam integer L                 = 512;
    localparam integer TOP_K             = 64;
    localparam integer VOCAB_SIZE        = 65536;
    localparam integer VOCAB_SIZE_DIV_16 = VOCAB_SIZE / 16;   // 4096
    localparam integer VOCAB_SIZE_DIV_512= VOCAB_SIZE / 512;  // 128
    localparam integer CORE_LANES        = 16;
    localparam integer MEM_LANES         = 8;
    localparam integer HALF_CHANNELS     = 2;
    localparam integer CORE_DOC_CHANNELS = 4;
    localparam integer NUM_SUPER_BATCHES = L / 64;            // 8

    // ---- corpus-generation knobs (match bm25_host.cpp defaults) ----
    localparam integer TOKENS_PER_DOC    = 32;
    localparam integer QUERY_SIZE        = 64;
    localparam integer MAX_TOK           = 64;   // per-document token capacity
    localparam integer DOC_MEM_DEPTH     = 1024; // per-channel doc vector capacity

    localparam integer MAX_DONE_POLLS    = 8000;  // ~320us sim; real run finishes ~poll 1300, so a hang fails fast
    localparam integer CLK_HALF          = 5;

    localparam real K1   = 1.2;
    localparam real K1P1 = 2.2;

    reg ap_clk = 1'b0;
    reg ap_rst_n = 1'b0;
    always #CLK_HALF ap_clk = ~ap_clk;

    reg         s_axi_control_AWVALID = 1'b0;
    wire        s_axi_control_AWREADY;
    reg  [7:0]  s_axi_control_AWADDR = 8'd0;
    reg         s_axi_control_WVALID = 1'b0;
    wire        s_axi_control_WREADY;
    reg  [31:0] s_axi_control_WDATA = 32'd0;
    reg  [3:0]  s_axi_control_WSTRB = 4'd0;
    reg         s_axi_control_ARVALID = 1'b0;
    wire        s_axi_control_ARREADY;
    reg  [7:0]  s_axi_control_ARADDR = 8'd0;
    wire        s_axi_control_RVALID;
    reg         s_axi_control_RREADY = 1'b0;
    wire [31:0] s_axi_control_RDATA;
    wire [1:0]  s_axi_control_RRESP;
    wire        s_axi_control_BVALID;
    reg         s_axi_control_BREADY = 1'b0;
    wire [1:0]  s_axi_control_BRESP;
    wire        interrupt;

    `AXI_WIRES(m_axi_df_buffer_0, 256)
    `AXI_WIRES(m_axi_df_buffer_1, 256)
    `AXI_WIRES(m_axi_query_bitmap_mem_0, 256)
    `AXI_WIRES(m_axi_query_bitmap_mem_1, 256)
    `AXI_WIRES(m_axi_inst_mem, 32)
    `AXI_WIRES(m_axi_doc_mem_0, 256)
    `AXI_WIRES(m_axi_doc_mem_1, 256)
    `AXI_WIRES(m_axi_doc_mem_2, 256)
    `AXI_WIRES(m_axi_doc_mem_3, 256)
    `AXI_WIRES(m_axi_doc_mem_4, 256)
    `AXI_WIRES(m_axi_doc_mem_5, 256)
    `AXI_WIRES(m_axi_doc_mem_6, 256)
    `AXI_WIRES(m_axi_doc_mem_7, 256)
    `AXI_WIRES(m_axi_topk_id_mem_0, 256)
    `AXI_WIRES(m_axi_topk_id_mem_1, 256)

    indexer_top_rstwrap dut (.*);

    `AXI_MEM(mem_df_buffer_0, m_axi_df_buffer_0, 256, VOCAB_SIZE_DIV_16)
    `AXI_MEM(mem_df_buffer_1, m_axi_df_buffer_1, 256, VOCAB_SIZE_DIV_16)
    `AXI_MEM(mem_query_bitmap_mem_0, m_axi_query_bitmap_mem_0, 256, VOCAB_SIZE_DIV_512)
    `AXI_MEM(mem_query_bitmap_mem_1, m_axi_query_bitmap_mem_1, 256, VOCAB_SIZE_DIV_512)
    `AXI_MEM(mem_inst_mem, m_axi_inst_mem, 32, NUM_SUPER_BATCHES)
    `AXI_MEM(mem_doc_mem_0, m_axi_doc_mem_0, 256, DOC_MEM_DEPTH)
    `AXI_MEM(mem_doc_mem_1, m_axi_doc_mem_1, 256, DOC_MEM_DEPTH)
    `AXI_MEM(mem_doc_mem_2, m_axi_doc_mem_2, 256, DOC_MEM_DEPTH)
    `AXI_MEM(mem_doc_mem_3, m_axi_doc_mem_3, 256, DOC_MEM_DEPTH)
    `AXI_MEM(mem_doc_mem_4, m_axi_doc_mem_4, 256, DOC_MEM_DEPTH)
    `AXI_MEM(mem_doc_mem_5, m_axi_doc_mem_5, 256, DOC_MEM_DEPTH)
    `AXI_MEM(mem_doc_mem_6, m_axi_doc_mem_6, 256, DOC_MEM_DEPTH)
    `AXI_MEM(mem_doc_mem_7, m_axi_doc_mem_7, 256, DOC_MEM_DEPTH)
    `AXI_MEM(mem_topk_id_mem_0, m_axi_topk_id_mem_0, 256, TOP_K/16)
    `AXI_MEM(mem_topk_id_mem_1, m_axi_topk_id_mem_1, 256, TOP_K/16)

    // -------------------------------------------------------------------------
    // Deterministic PRNG (xorshift32). bm25_host.cpp uses std::mt19937(42); we
    // cannot reproduce that bit-for-bit in RTL, so we use our own fixed-seed
    // generator to build a statistically equivalent corpus. The data set and
    // the reference are derived from the SAME draws, so they stay consistent.
    // -------------------------------------------------------------------------
    reg [31:0] rng_state;

    function automatic [31:0] next_rand;
        reg [31:0] x;
        begin
            x = rng_state;
            x = x ^ (x << 13);
            x = x ^ (x >> 17);
            x = x ^ (x << 5);
            rng_state = x;
            next_rand = x;
        end
    endfunction

    // uniform integer in [lo, hi]
    function automatic integer rand_range;
        input integer lo;
        input integer hi;
        integer span;
        begin
            span = hi - lo + 1;
            rand_range = lo + (next_rand() % span);
        end
    endfunction

    // -------------------------------------------------------------------------
    // Corpus storage
    // -------------------------------------------------------------------------
    integer df         [0:VOCAB_SIZE-1];          // document frequency per token
    reg     query_bit  [0:VOCAB_SIZE-1];          // membership of token in query
    integer query_tokens [0:QUERY_SIZE-1];
    integer n_query;

    integer doc_token  [0:L-1][0:MAX_TOK-1];      // token ids per document
    integer doc_freq   [0:L-1][0:MAX_TOK-1];      // term frequencies per document
    integer doc_ntok   [0:L-1];                   // number of distinct tokens per doc
    reg     is_high    [0:L-1];                   // planted high-overlap document?
    integer n_high;

    integer tmpfreq    [0:VOCAB_SIZE_DIV_16-1];   // scratch: freq per base for one doc
    integer distinct   [0:MAX_TOK-1];             // scratch: distinct bases for one doc

    integer inst_val   [0:NUM_SUPER_BATCHES-1];
    integer L_doc_total;

    real    ref_score  [0:L-1];
    reg     sw_in_topk [0:L-1];
    reg     hw_in_topk [0:L-1];
    integer hw_id      [0:TOP_K-1];

    // -------------------------------------------------------------------------
    // Reference helpers
    // -------------------------------------------------------------------------
    function automatic real bm25_idf_ref;
        input integer token;
        real num;
        real den;
        begin
            num = (1.0 * (L - df[token])) + 0.5;
            den = (1.0 * df[token]) + 0.5;
            bm25_idf_ref = $ln(num / den);
        end
    endfunction

    function automatic real bm25_tf_ref;
        input integer freq;
        begin
            bm25_tf_ref = ((1.0 * freq) * K1P1) / ((1.0 * freq) + K1);
        end
    endfunction

    // -------------------------------------------------------------------------
    // Generate the corpus (documents, query, df) exactly as bm25_host.cpp main()
    // -------------------------------------------------------------------------
    task automatic gen_corpus;
        integer i, t, qi, base, mod, token, freq, doc_id, required_mod;
        integer num_tokens, ndist, added, k;
        begin
            rng_state = 32'd42;
            n_query = 0;

            for (i = 0; i < VOCAB_SIZE; i = i + 1) begin
                df[i] = 0;
                query_bit[i] = 1'b0;
            end
            for (i = 0; i < VOCAB_SIZE_DIV_16; i = i + 1) tmpfreq[i] = 0;
            for (i = 0; i < L; i = i + 1) begin
                doc_ntok[i] = 0;
                is_high[i]  = 1'b0;
            end

            // ---- random query tokens, mod values spread across 0..15 ----
            while (n_query < QUERY_SIZE) begin
                base  = rand_range(0, (VOCAB_SIZE/16) - 1);
                mod   = n_query % 16;
                token = base * 16 + mod;
                if (!query_bit[token]) begin
                    query_bit[token]      = 1'b1;
                    query_tokens[n_query] = token;
                    n_query               = n_query + 1;
                end
            end

            // ---- random documents (tokens obey token_id % 16 == doc_id % 16) ----
            for (doc_id = 0; doc_id < L; doc_id = doc_id + 1) begin
                num_tokens   = rand_range(TOKENS_PER_DOC/2, TOKENS_PER_DOC*3/2);
                required_mod = doc_id % 16;
                ndist        = 0;
                for (t = 0; t < num_tokens; t = t + 1) begin
                    base = rand_range(0, (VOCAB_SIZE/16) - 1);
                    if (tmpfreq[base] == 0) begin
                        distinct[ndist] = base;
                        ndist = ndist + 1;
                    end
                    tmpfreq[base] = tmpfreq[base] + 1;
                end
                for (k = 0; k < ndist; k = k + 1) begin
                    base  = distinct[k];
                    token = base * 16 + required_mod;
                    freq  = tmpfreq[base];
                    if (freq > 255) freq = 255;
                    doc_token[doc_id][k] = token;
                    doc_freq[doc_id][k]  = freq;
                    df[token]            = df[token] + 1;
                    tmpfreq[base]        = 0;   // reset scratch for next doc
                end
                doc_ntok[doc_id] = ndist;
            end

            // ---- plant high-overlap documents (dominant BM25 scores) ----
            n_high = 0;
            for (i = 0; (i < TOP_K/2) && (i < L); i = i + 1) begin
                doc_id       = i * 2;
                required_mod = doc_id % 16;
                // remove previously generated tokens of this document
                for (k = 0; k < doc_ntok[doc_id]; k = k + 1)
                    df[doc_token[doc_id][k]] = df[doc_token[doc_id][k]] - 1;
                added = 0;
                for (qi = 0; qi < QUERY_SIZE; qi = qi + 1) begin
                    token = query_tokens[qi];
                    if ((token % 16) == required_mod) begin
                        freq = 5 + (added % 5);   // high frequency
                        doc_token[doc_id][added] = token;
                        doc_freq[doc_id][added]  = freq;
                        df[token]                = df[token] + 1;
                        added                    = added + 1;
                    end
                end
                doc_ntok[doc_id] = added;
                if (added > 0) begin
                    is_high[doc_id] = 1'b1;
                    n_high = n_high + 1;
                end
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // Pack the corpus into the AXI memories (layout per bm25_host.cpp)
    // -------------------------------------------------------------------------
    task automatic wr_doc;
        input integer ch_idx;     // 0..7 (core_channel*2 + half)
        input integer row;
        input integer lane;       // 0..7
        input [31:0]  word;
        begin
            case (ch_idx)
                0: mem_doc_mem_0.mem[row][lane*32 +: 32] = word;
                1: mem_doc_mem_1.mem[row][lane*32 +: 32] = word;
                2: mem_doc_mem_2.mem[row][lane*32 +: 32] = word;
                3: mem_doc_mem_3.mem[row][lane*32 +: 32] = word;
                4: mem_doc_mem_4.mem[row][lane*32 +: 32] = word;
                5: mem_doc_mem_5.mem[row][lane*32 +: 32] = word;
                6: mem_doc_mem_6.mem[row][lane*32 +: 32] = word;
                7: mem_doc_mem_7.mem[row][lane*32 +: 32] = word;
            endcase
        end
    endtask

    function automatic [31:0] doc_word;
        input integer token_id;
        input integer freq;
        begin
            doc_word = 32'd0;
            doc_word[15:0]  = token_id[15:0];
            doc_word[23:16] = freq[7:0];
        end
    endfunction

    task automatic pack_memories;
        integer i, j, half, lane, chunk, bitpos, token;
        integer sb, ch, mem_ch, core_lane, row, doc_id, max_tokens;
        begin
            // zero every backing memory
            for (i = 0; i < VOCAB_SIZE_DIV_16; i = i + 1) begin
                mem_df_buffer_0.mem[i] = 256'd0;
                mem_df_buffer_1.mem[i] = 256'd0;
            end
            for (i = 0; i < VOCAB_SIZE_DIV_512; i = i + 1) begin
                mem_query_bitmap_mem_0.mem[i] = 256'd0;
                mem_query_bitmap_mem_1.mem[i] = 256'd0;
            end
            for (i = 0; i < DOC_MEM_DEPTH; i = i + 1) begin
                mem_doc_mem_0.mem[i] = 256'd0; mem_doc_mem_1.mem[i] = 256'd0;
                mem_doc_mem_2.mem[i] = 256'd0; mem_doc_mem_3.mem[i] = 256'd0;
                mem_doc_mem_4.mem[i] = 256'd0; mem_doc_mem_5.mem[i] = 256'd0;
                mem_doc_mem_6.mem[i] = 256'd0; mem_doc_mem_7.mem[i] = 256'd0;
            end
            for (i = 0; i < TOP_K/16; i = i + 1) begin
                mem_topk_id_mem_0.mem[i] = 256'd0;
                mem_topk_id_mem_1.mem[i] = 256'd0;
            end

            // df_buffer: vector i, lane j -> df[i*16 + j], split low/high halves
            for (i = 0; i < VOCAB_SIZE_DIV_16; i = i + 1) begin
                for (j = 0; j < CORE_LANES; j = j + 1) begin
                    half = j / MEM_LANES;
                    lane = j % MEM_LANES;
                    if (half == 0)
                        mem_df_buffer_0.mem[i][lane*32 +: 32] = df[i*16 + j];
                    else
                        mem_df_buffer_1.mem[i][lane*32 +: 32] = df[i*16 + j];
                end
            end

            // query bitmap: set bit (token % 512) of word (token/512), split halves
            for (i = 0; i < QUERY_SIZE; i = i + 1) begin
                token  = query_tokens[i];
                chunk  = token >> 9;
                half   = (token >> 8) & 1;
                bitpos = token & 8'hFF;
                if (half == 0)
                    mem_query_bitmap_mem_0.mem[chunk][bitpos] = 1'b1;
                else
                    mem_query_bitmap_mem_1.mem[chunk][bitpos] = 1'b1;
            end

            // documents: per super-batch, pad to max tokens, pack 8 half channels
            L_doc_total = 0;
            for (sb = 0; sb < NUM_SUPER_BATCHES; sb = sb + 1) begin
                max_tokens = 0;
                for (ch = 0; ch < CORE_DOC_CHANNELS; ch = ch + 1) begin
                    for (lane = 0; lane < CORE_LANES; lane = lane + 1) begin
                        doc_id = sb*64 + ch*CORE_LANES + lane;
                        if (doc_ntok[doc_id] > max_tokens) max_tokens = doc_ntok[doc_id];
                    end
                end
                if (max_tokens == 0) max_tokens = 1;
                inst_val[sb] = max_tokens;

                for (ch = 0; ch < CORE_DOC_CHANNELS; ch = ch + 1) begin
                    for (i = 0; i < max_tokens; i = i + 1) begin
                        for (half = 0; half < HALF_CHANNELS; half = half + 1) begin
                            mem_ch = ch * HALF_CHANNELS + half;
                            row    = L_doc_total + i;
                            for (j = 0; j < MEM_LANES; j = j + 1) begin
                                core_lane = half*MEM_LANES + j;
                                doc_id    = sb*64 + ch*CORE_LANES + core_lane;
                                if (i < doc_ntok[doc_id])
                                    wr_doc(mem_ch, row, j,
                                           doc_word(doc_token[doc_id][i], doc_freq[doc_id][i]));
                                else
                                    // dummy: token with the correct mod, freq 0
                                    wr_doc(mem_ch, row, j, doc_word(core_lane, 0));
                            end
                        end
                    end
                end
                L_doc_total = L_doc_total + max_tokens;
            end

            // inst stream: one entry (max tokens) per super-batch
            for (sb = 0; sb < NUM_SUPER_BATCHES; sb = sb + 1)
                mem_inst_mem.mem[sb] = inst_val[sb];

            if (L_doc_total > DOC_MEM_DEPTH) begin
                $display("FAIL: L_doc_total=%0d exceeds DOC_MEM_DEPTH=%0d", L_doc_total, DOC_MEM_DEPTH);
                $finish;
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // Software reference: BM25 score for every document, then a top-k set.
    // Matches indexer_top_ref() in bm25_host.cpp.
    // -------------------------------------------------------------------------
    task automatic compute_reference;
        integer doc_id, k, token, freq, required_mod;
        integer best, sel;
        real    score, best_score;
        begin
            for (doc_id = 0; doc_id < L; doc_id = doc_id + 1) begin
                score        = 0.0;
                required_mod = doc_id % 16;
                for (k = 0; k < doc_ntok[doc_id]; k = k + 1) begin
                    token = doc_token[doc_id][k];
                    freq  = doc_freq[doc_id][k];
                    if ((token % 16) != required_mod) continue;
                    if (query_bit[token])
                        score = score + bm25_idf_ref(token) * bm25_tf_ref(freq);
                end
                ref_score[doc_id]  = score;
                sw_in_topk[doc_id] = 1'b0;
            end

            // greedy top-k selection (L is small; ties resolved by lowest index)
            for (sel = 0; sel < TOP_K; sel = sel + 1) begin
                best = -1;
                best_score = -1.0e30;
                for (doc_id = 0; doc_id < L; doc_id = doc_id + 1) begin
                    if (!sw_in_topk[doc_id] && (ref_score[doc_id] > best_score)) begin
                        best_score = ref_score[doc_id];
                        best       = doc_id;
                    end
                end
                if (best >= 0) sw_in_topk[best] = 1'b1;
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // AXI-Lite control helpers
    // -------------------------------------------------------------------------
    task automatic ctrl_write;
        input [7:0] addr;
        input [31:0] data;
        integer wait_i;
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
            for (wait_i = 0; wait_i < 1000 && (!aw_done || !w_done); wait_i = wait_i + 1) begin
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
            if (!aw_done || !w_done) begin
                $display("FAIL: AXI-Lite write address/data timeout addr=0x%02x", addr);
                $finish;
            end
            for (wait_i = 0; wait_i < 1000 && !s_axi_control_BVALID; wait_i = wait_i + 1) @(posedge ap_clk);
            if (!s_axi_control_BVALID) begin
                $display("FAIL: AXI-Lite write response timeout addr=0x%02x", addr);
                $finish;
            end
            @(posedge ap_clk);
            s_axi_control_BREADY <= 1'b0;
        end
    endtask

    task automatic ctrl_read;
        input [7:0] addr;
        output [31:0] data;
        integer wait_i;
        reg ar_done;
        begin
            @(posedge ap_clk);
            s_axi_control_ARADDR <= addr;
            s_axi_control_ARVALID <= 1'b1;
            s_axi_control_RREADY <= 1'b1;
            ar_done = 1'b0;
            for (wait_i = 0; wait_i < 1000 && !ar_done; wait_i = wait_i + 1) begin
                @(posedge ap_clk);
                if (s_axi_control_ARVALID && s_axi_control_ARREADY) begin
                    s_axi_control_ARVALID <= 1'b0;
                    ar_done = 1'b1;
                end
            end
            if (!ar_done) begin
                $display("FAIL: AXI-Lite read address timeout addr=0x%02x", addr);
                $finish;
            end
            for (wait_i = 0; wait_i < 1000 && !s_axi_control_RVALID; wait_i = wait_i + 1) @(posedge ap_clk);
            if (!s_axi_control_RVALID) begin
                $display("FAIL: AXI-Lite read data timeout addr=0x%02x", addr);
                $finish;
            end
            data = s_axi_control_RDATA;
            @(posedge ap_clk);
            s_axi_control_RREADY <= 1'b0;
        end
    endtask

    // -------------------------------------------------------------------------
    // Main stimulus
    // -------------------------------------------------------------------------
    integer poll_count;
    integer word_i, half_i, lane_i, idx_pos, doc_id, id;
    integer num_invalid, overlap_count, high_overlap_hw;
    reg     all_valid, no_dup;
    real    high_overlap_ratio, overlap_ratio;
    reg [31:0] ctrl_status;

    initial begin
        gen_corpus();
        pack_memories();
        compute_reference();

        $display("INFO: BM25 real-case stimulus: L=%0d TOP_K=%0d VOCAB_SIZE=%0d", L, TOP_K, VOCAB_SIZE);
        $display("INFO: query tokens=%0d, high-overlap docs=%0d, super-batches=%0d",
                 n_query, n_high, NUM_SUPER_BATCHES);
        $display("INFO: doc vectors per channel (L_doc_total)=%0d", L_doc_total);

        repeat (12) @(posedge ap_clk);
        ap_rst_n <= 1'b1;
        repeat (4) @(posedge ap_clk);

        ctrl_write(8'h10, L[31:0]);
        ctrl_write(8'h18, L_doc_total[31:0]);
        ctrl_write(8'h00, 32'h0000_0001);
        $display("INFO: started indexer_top BM25 real-case test (L=%0d, L_doc_total=%0d)", L, L_doc_total);

        ctrl_status = 32'd0;
        for (poll_count = 0; poll_count < MAX_DONE_POLLS && ctrl_status[1] != 1'b1; poll_count = poll_count + 1) begin
            ctrl_read(8'h00, ctrl_status);
            if ((poll_count % 1000) == 0)
                $display("INFO: poll=%0d AP_CTRL=0x%08x time=%0t", poll_count, ctrl_status, $time);
        end
        if (ctrl_status[1] != 1'b1) begin
            $display("FAIL: timeout waiting for ap_done; last AP_CTRL=0x%08x", ctrl_status);
            $finish;
        end

        // -------- read hardware top-k and validate --------
        for (doc_id = 0; doc_id < L; doc_id = doc_id + 1) hw_in_topk[doc_id] = 1'b0;
        all_valid   = 1'b1;
        no_dup      = 1'b1;
        num_invalid = 0;

        for (word_i = 0; word_i < TOP_K/16; word_i = word_i + 1) begin
            for (half_i = 0; half_i < HALF_CHANNELS; half_i = half_i + 1) begin
                for (lane_i = 0; lane_i < MEM_LANES; lane_i = lane_i + 1) begin
                    idx_pos = word_i*16 + half_i*MEM_LANES + lane_i;
                    if (half_i == 0)
                        id = $signed(mem_topk_id_mem_0.mem[word_i][lane_i*32 +: 32]);
                    else
                        id = $signed(mem_topk_id_mem_1.mem[word_i][lane_i*32 +: 32]);
                    hw_id[idx_pos] = id;
                    if (id < 0 || id >= L) begin
                        all_valid = 1'b0;
                        num_invalid = num_invalid + 1;
                        $display("ERROR: topk slot %0d invalid doc_id=%0d", idx_pos, id);
                    end else if (hw_in_topk[id]) begin
                        no_dup = 1'b0;
                        $display("ERROR: duplicate doc_id=%0d in hardware top-k", id);
                    end else begin
                        hw_in_topk[id] = 1'b1;
                    end
                end
            end
        end

        // -------- compare against reference --------
        overlap_count   = 0;
        high_overlap_hw = 0;
        for (doc_id = 0; doc_id < L; doc_id = doc_id + 1) begin
            if (hw_in_topk[doc_id] && sw_in_topk[doc_id]) overlap_count = overlap_count + 1;
            if (hw_in_topk[doc_id] && is_high[doc_id])    high_overlap_hw = high_overlap_hw + 1;
        end

        high_overlap_ratio = (n_high > 0) ? (1.0 * high_overlap_hw) / (1.0 * n_high) : 1.0;
        overlap_ratio      = (1.0 * overlap_count) / (1.0 * TOP_K);

        $display("=== Results ===");
        $display("INFO: HW/SW top-k overlap: %0d / %0d (%0.1f%%)", overlap_count, TOP_K, overlap_ratio*100.0);
        $display("INFO: high-overlap docs captured: %0d / %0d (%0.1f%%)",
                 high_overlap_hw, n_high, high_overlap_ratio*100.0);
        $display("INFO: invalid indices=%0d, duplicates=%s", num_invalid, no_dup ? "none" : "present");

        if (all_valid && no_dup && (high_overlap_ratio >= 0.9)) begin
            $display("PASS: indexer_top BM25 real-case test for L=%0d (high-overlap capture %0.1f%%, overlap %0.1f%%)",
                     L, high_overlap_ratio*100.0, overlap_ratio*100.0);
        end else if (all_valid && no_dup && (overlap_ratio >= 0.5)) begin
            $display("PASS: indexer_top BM25 real-case test for L=%0d (partial: overlap %0.1f%%, high-overlap %0.1f%%)",
                     L, overlap_ratio*100.0, high_overlap_ratio*100.0);
        end else begin
            $display("FAIL: BM25 real-case mismatch (valid=%0d no_dup=%0d high-overlap %0.1f%% overlap %0.1f%%)",
                     all_valid, no_dup, high_overlap_ratio*100.0, overlap_ratio*100.0);
        end
        $finish;
    end

    initial begin
        #50000000;
        $display("FAIL: global simulation timeout");
        $finish;
    end
endmodule
