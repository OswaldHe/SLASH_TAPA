`timescale 1ns/1ps

package fp32_emu_pkg;
    function automatic real pow2;
        input integer exp;
        integer i;
        real value;
        begin
            value = 1.0;
            if (exp >= 0) begin
                for (i = 0; i < exp; i = i + 1) value = value * 2.0;
            end else begin
                for (i = 0; i < -exp; i = i + 1) value = value / 2.0;
            end
            pow2 = value;
        end
    endfunction

    function automatic real fp32_to_real;
        input [31:0] bits;
        integer exp;
        integer frac;
        real mant;
        real value;
        begin
            exp = bits[30:23];
            frac = bits[22:0];
            if (exp == 0) begin
                value = 0.0;
            end else if (exp == 255) begin
                value = 3.402823e38;
            end else begin
                mant = 1.0 + (frac / 8388608.0);
                value = mant * pow2(exp - 127);
            end
            fp32_to_real = bits[31] ? -value : value;
        end
    endfunction

    function automatic [31:0] real_to_fp32;
        input real value;
        real ax;
        integer exp;
        integer frac;
        reg sign;
        begin
            if (value == 0.0) begin
                real_to_fp32 = 32'h0000_0000;
            end else begin
                sign = value < 0.0;
                ax = sign ? -value : value;
                exp = 127;
                while (ax >= 2.0) begin
                    ax = ax / 2.0;
                    exp = exp + 1;
                end
                while (ax < 1.0) begin
                    ax = ax * 2.0;
                    exp = exp - 1;
                end
                frac = $rtoi(((ax - 1.0) * 8388608.0) + 0.5);
                if (frac >= 8388608) begin
                    frac = 0;
                    exp = exp + 1;
                end
                if (exp <= 0) begin
                    real_to_fp32 = 32'h0000_0000;
                end else if (exp >= 255) begin
                    real_to_fp32 = {sign, 8'hfe, 23'h7fffff};
                end else begin
                    real_to_fp32 = {sign, exp[7:0], frac[22:0]};
                end
            end
        end
    endfunction

    function automatic [31:0] sitofp32;
        input [31:0] bits;
        integer signed_value;
        begin
            signed_value = $signed(bits);
            sitofp32 = real_to_fp32(signed_value);
        end
    endfunction

    function automatic [7:0] fcmp32;
        input [31:0] a_bits;
        input [31:0] b_bits;
        input [7:0] op;
        real a;
        real b;
        reg result;
        begin
            a = fp32_to_real(a_bits);
            b = fp32_to_real(b_bits);
            case (op)
                8'b00010100: result = (a == b); // EQ
                8'b00100100: result = (a > b);  // GT
                8'b00110100: result = (a >= b); // GE
                8'b00001100: result = (a < b);  // LT
                8'b00011100: result = (a <= b); // LE
                8'b00101100: result = (a != b); // NE
                default:     result = 1'b0;
            endcase
            fcmp32 = {7'd0, result};
        end
    endfunction
endpackage

module bm25_idf_fadd_32ns_32ns_32_1_primitive_dsp_1_ip (
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    input wire s_axis_b_tvalid,
    input wire [31:0] s_axis_b_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid & s_axis_b_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32(fp32_to_real(s_axis_a_tdata) + fp32_to_real(s_axis_b_tdata));
endmodule

module bm25_tf_weight_fadd_32ns_32ns_32_1_primitive_dsp_1_ip (
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    input wire s_axis_b_tvalid,
    input wire [31:0] s_axis_b_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid & s_axis_b_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32(fp32_to_real(s_axis_a_tdata) + fp32_to_real(s_axis_b_tdata));
endmodule

module bm25_score_acc_fadd_32ns_32ns_32_1_primitive_dsp_1_ip (
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    input wire s_axis_b_tvalid,
    input wire [31:0] s_axis_b_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid & s_axis_b_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32(fp32_to_real(s_axis_a_tdata) + fp32_to_real(s_axis_b_tdata));
endmodule

module bm25_idf_fmul_32ns_32ns_32_2_primitive_dsp_1_ip (
    input wire aclk,
    input wire aclken,
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    input wire s_axis_b_tvalid,
    input wire [31:0] s_axis_b_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid & s_axis_b_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32(fp32_to_real(s_axis_a_tdata) * fp32_to_real(s_axis_b_tdata));
    wire _unused = &{1'b0, aclk, aclken, 1'b0};
endmodule

module bm25_tf_weight_fmul_32ns_32ns_32_2_primitive_dsp_1_ip (
    input wire aclk,
    input wire aclken,
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    input wire s_axis_b_tvalid,
    input wire [31:0] s_axis_b_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid & s_axis_b_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32(fp32_to_real(s_axis_a_tdata) * fp32_to_real(s_axis_b_tdata));
    wire _unused = &{1'b0, aclk, aclken, 1'b0};
endmodule

module bm25_score_mul_fmul_32ns_32ns_32_2_primitive_dsp_1_ip (
    input wire aclk,
    input wire aclken,
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    input wire s_axis_b_tvalid,
    input wire [31:0] s_axis_b_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid & s_axis_b_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32(fp32_to_real(s_axis_a_tdata) * fp32_to_real(s_axis_b_tdata));
    wire _unused = &{1'b0, aclk, aclken, 1'b0};
endmodule

module bm25_idf_frecip_32ns_32ns_32_10_full_dsp_1_ip (
    input wire aclk,
    input wire aclken,
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32(1.0 / fp32_to_real(s_axis_a_tdata));
    wire _unused = &{1'b0, aclk, aclken, 1'b0};
endmodule

module bm25_tf_weight_frecip_32ns_32ns_32_10_full_dsp_1_ip (
    input wire aclk,
    input wire aclken,
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32(1.0 / fp32_to_real(s_axis_a_tdata));
    wire _unused = &{1'b0, aclk, aclken, 1'b0};
endmodule

module bm25_idf_flog_32ns_32ns_32_10_med_dsp_1_ip (
    input wire aclk,
    input wire aclken,
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid;
    always @(*) m_axis_result_tdata = real_to_fp32($ln(fp32_to_real(s_axis_a_tdata)));
    wire _unused = &{1'b0, aclk, aclken, 1'b0};
endmodule

module bm25_idf_sitofp_32ns_32_3_no_dsp_1_ip (
    input wire aclk,
    input wire aclken,
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid;
    always @(*) m_axis_result_tdata = sitofp32(s_axis_a_tdata);
    wire _unused = &{1'b0, aclk, aclken, 1'b0};
endmodule

module bm25_tf_weight_sitofp_32ns_32_3_no_dsp_1_ip (
    input wire aclk,
    input wire aclken,
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    output wire m_axis_result_tvalid,
    output reg [31:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid;
    always @(*) m_axis_result_tdata = sitofp32(s_axis_a_tdata);
    wire _unused = &{1'b0, aclk, aclken, 1'b0};
endmodule

module topk_parallel_cmp_fcmp_32ns_32ns_1_1_no_dsp_1_ip (
    input wire s_axis_a_tvalid,
    input wire [31:0] s_axis_a_tdata,
    input wire s_axis_b_tvalid,
    input wire [31:0] s_axis_b_tdata,
    input wire s_axis_operation_tvalid,
    input wire [7:0] s_axis_operation_tdata,
    output wire m_axis_result_tvalid,
    output reg [7:0] m_axis_result_tdata
);
    import fp32_emu_pkg::*;
    assign m_axis_result_tvalid = s_axis_a_tvalid & s_axis_b_tvalid & s_axis_operation_tvalid;
    always @(*) m_axis_result_tdata = fcmp32(s_axis_a_tdata, s_axis_b_tdata, s_axis_operation_tdata);
endmodule
