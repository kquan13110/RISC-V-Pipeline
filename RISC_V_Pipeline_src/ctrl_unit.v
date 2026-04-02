// =============================================================================
// File: ctrl_unit.v
// =============================================================================
module ctrl_unit (
    input  wire [6:0] op, funct7,
    input  wire [2:0] funct3,
    output wire       reg_we, mem_we, alu_src, jump, branch,
    output wire [1:0] res_src, 
    output wire [2:0] imm_sel, 
    output wire [3:0] alu_ctrl
);
    wire [1:0] alu_op_w;

    cu_main u_cu_main (
        .opcode   (op),
        .res_src  (res_src),
        .imm_sel  (imm_sel),
        .alu_op   (alu_op_w),
        .mem_we   (mem_we),
        .alu_src  (alu_src),
        .reg_we   (reg_we),
        .jump     (jump),
        .branch   (branch)
    );

    cu_alu u_cu_alu (
        .alu_op   (alu_op_w),
        .funct3   (funct3),
        .funct7_5 (funct7[5]),
        .opcode   (op),
        .alu_ctrl (alu_ctrl)
    );
endmodule