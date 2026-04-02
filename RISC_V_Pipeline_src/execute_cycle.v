// =============================================================================
// File: execute_cycle.v
// =============================================================================
module execute_cycle (
    input  wire [1:0]  forward_a_e, forward_b_e, 
    input  wire        jump_e, branch_e, alu_src_e,
    input  wire [3:0]  alu_control_e,
    input  wire [31:0] alu_result_m, read_data_1_e, read_data_2_e, imm_ext_e, pc_e, pc_plus_4_e, result_w,
    input  wire [4:0]  rd_e, 
    
    output wire [31:0] pc_target_e, alu_result_e, write_data_e, 
    output wire        pc_src_e
);
    wire [31:0] src_a, src_b_fwd, src_b_final;
    wire [31:0] alu_op_a;
    wire        alu_zero;

    // MUX Forwarding cho Source A
    mux_3x1 u_mux_fwd_a (
        .d0(read_data_1_e), .d1(result_w), .d2(alu_result_m),
        .sel(forward_a_e), .y(src_a)
    );

    // MUX Forwarding cho Source B
    mux_3x1 u_mux_fwd_b (
        .d0(read_data_2_e), .d1(result_w), .d2(alu_result_m),
        .sel(forward_b_e), .y(src_b_fwd)
    );

    // MUX chọn Imm hoặc Reg cho Source B của ALU
    mux_2x1 u_mux_alu_b (
        .d0(src_b_fwd), .d1(imm_ext_e),
        .sel(alu_src_e), .y(src_b_final)
    );

    // Bắt lệnh AUIPC: Dùng PC thay vì Register A
    assign alu_op_a = (alu_control_e == 4'b1000) ? pc_e : src_a;

    // Bộ tính toán ALU
    alu_core u_alu (
        .src_a      (alu_op_a),
        .src_b      (src_b_final),
        .alu_ctrl   (alu_control_e),
        .zero       (alu_zero),
        .alu_res    (alu_result_e)
    );

    // Bộ cộng tính địa chỉ nhảy (Branch/Jump)
    rv_adder u_br_adder (
        .op1        (pc_e),
        .op2        (imm_ext_e),
        .res        (pc_target_e)
    );

    // Tín hiệu điều khiển PC
    assign pc_src_e = (alu_zero & branch_e) | jump_e;
    
    // Dữ liệu ghi ra bộ nhớ cho lệnh SW (lấy giá trị đã forward)
    assign write_data_e = src_b_fwd;

endmodule