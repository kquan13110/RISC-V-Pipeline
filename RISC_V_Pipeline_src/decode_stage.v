// =============================================================================
// File: decode_stage.v
// =============================================================================
module decode_cycle (
    input  wire        clk, rst, reg_write_w,
    input  wire [4:0]  rd_w,
    input  wire [31:0] instr_d, result_w, pc_in, pc_plus_4_in, // pc_in và pc_plus_4_in pass qua neu can thiết
    
    output wire [31:0] imm_ext_d, read_data_1_d, read_data_2_d,
    output wire [4:0]  rs1_d, rs2_d, rd_d,
    
    output wire        reg_write_d, mem_write_d, jump_d, branch_d, alu_src_d,
    output wire [1:0]  result_src_d,
    output wire [3:0]  alu_control_d
);
    wire [2:0] imm_sel_w;

    // Tách địa chỉ thanh ghi
    assign rs1_d = instr_d[19:15];
    assign rs2_d = instr_d[24:20];
    assign rd_d  = instr_d[11:7];

    ctrl_unit u_control_unit (
        .op       (instr_d[6:0]),
        .funct3   (instr_d[14:12]),
        .funct7   (instr_d[31:25]),
        .reg_we   (reg_write_d),
        .res_src  (result_src_d),
        .mem_we   (mem_write_d),
        .jump     (jump_d),
        .branch   (branch_d),
        .alu_ctrl (alu_control_d),
        .alu_src  (alu_src_d),
        .imm_sel  (imm_sel_w)
    );

    reg_file u_register_file (
        .clk       (clk),
        .rst_n     (rst), // Sử dụng tín hiệu rst từ top truyền xuống
        .we        (reg_write_w),
        .rs1_addr  (rs1_d),
        .rs2_addr  (rs2_d),
        .rd_addr   (rd_w),
        .rd_data   (result_w),
        .rs1_data  (read_data_1_d),
        .rs2_data  (read_data_2_d)
    );

    imm_gen u_imm_gen (
        .inst      (instr_d),
        .imm_sel   (imm_sel_w),
        .imm_out   (imm_ext_d)
    );

endmodule