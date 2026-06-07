// Simulation replacement for the generated Xilinx floating-point IP.
//
// The generated HLS wrapper expects a combinational single-precision adder with
// AXI-stream-like data/valid ports.  This model covers the positive finite values
// used by the VecAdd RTL smoke test and avoids depending on encrypted/private IP.

`timescale 1ns/1ps

module Add_fadd_32ns_32ns_32_1_primitive_dsp_1_ip (
    input  wire        s_axis_a_tvalid,
    input  wire [31:0] s_axis_a_tdata,
    input  wire        s_axis_b_tvalid,
    input  wire [31:0] s_axis_b_tdata,
    output wire        m_axis_result_tvalid,
    output wire [31:0] m_axis_result_tdata
);

function [31:0] fp32_add_pos;
    input [31:0] a;
    input [31:0] b;
    reg [7:0] exp_a;
    reg [7:0] exp_b;
    reg [7:0] exp_r;
    reg [27:0] mant_a;
    reg [27:0] mant_b;
    reg [27:0] mant_sum;
    integer shift;
    begin
        if (a[30:0] == 31'd0) begin
            fp32_add_pos = b;
        end else if (b[30:0] == 31'd0) begin
            fp32_add_pos = a;
        end else begin
            exp_a = a[30:23];
            exp_b = b[30:23];
            mant_a = {1'b0, 1'b1, a[22:0], 3'b000};
            mant_b = {1'b0, 1'b1, b[22:0], 3'b000};

            if (exp_a >= exp_b) begin
                exp_r = exp_a;
                shift = exp_a - exp_b;
                mant_b = (shift >= 28) ? 28'd0 : (mant_b >> shift);
            end else begin
                exp_r = exp_b;
                shift = exp_b - exp_a;
                mant_a = (shift >= 28) ? 28'd0 : (mant_a >> shift);
            end

            mant_sum = mant_a + mant_b;
            if (mant_sum[27]) begin
                mant_sum = mant_sum >> 1;
                exp_r = exp_r + 8'd1;
            end else begin
                while (!mant_sum[26] && exp_r != 8'd0) begin
                    mant_sum = mant_sum << 1;
                    exp_r = exp_r - 8'd1;
                end
            end

            fp32_add_pos = {1'b0, exp_r, mant_sum[25:3]};
        end
    end
endfunction

assign m_axis_result_tvalid = s_axis_a_tvalid & s_axis_b_tvalid;
assign m_axis_result_tdata = fp32_add_pos(s_axis_a_tdata, s_axis_b_tdata);

endmodule
