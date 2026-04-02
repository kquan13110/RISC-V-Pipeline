// =============================================================================
// File: top_module.v
// Description: RV32I Pipelined Processor Top Level
// =============================================================================

module rv32i_core_top (
    input wire clk,
    input wire rst // Su dung rst dong bo
);

    // --- Tín hiệu kết nối giữa các chặng ---
    // Fetch
    wire [31:0] pc_f, pc_p4_f, inst_f, pc_target_e;
    wire pc_sel_e, stall_f;
    
    // Decode
    wire [31:0] inst_d, pc_d, pc_p4_d, rd1_d, rd2_d, imm_d;
    wire [4:0]  rs1_d, rs2_d, rd_d;
    wire [3:0]  alu_ctrl_d;
    wire [1:0]  res_src_d;
    wire        reg_we_d, mem_we_d, jump_d, br_d, alu_src_d, stall_d, flush_d;

    // Execute
    wire [31:0] rd1_e, rd2_e, imm_e, pc_e, pc_p4_e, alu_res_e, wdata_e;
    wire [4:0]  rs1_e, rs2_e, rd_e;
    wire [3:0]  alu_ctrl_e;
    wire [1:0]  res_src_e, fwd_a_e, fwd_b_e;
    wire        reg_we_e, mem_we_e, jump_e, br_e, alu_src_e, flush_e;

    // Memory
    wire [31:0] alu_res_m, wdata_m, pc_p4_m, rdata_m;
    wire [4:0]  rd_m;
    wire [1:0]  res_src_m;
    wire        reg_we_m, mem_we_m;

    // Writeback
    wire [31:0] alu_res_w, rdata_w, pc_p4_w, final_res_w;
    wire [4:0]  rd_w;
    wire [1:0]  res_src_w;
    wire        reg_we_w;

    // --- Khối logic điều khiển Stall/Enable ---
    wire en_f = ~stall_f;
    wire en_d = ~stall_d;

    // --- Thực thi các chặng (Stages) ---

    // 1. Fetch Stage
    fetch_cycle u_fetch (
        .clk(clk), .rst(rst), .en(en_f),
        .pc_src_e(pc_sel_e), .pc_target_e(pc_target_e),
        .instr_f(inst_f), .pc_f(pc_f), .pc_plus_4_f(pc_p4_f)
    );

    // Pipeline Reg: IF -> ID
    reg_if_id u_reg_if_id (
        .clk(clk), .rst_n(rst), .flush(flush_d), .hold_n(en_d),
        .inst_if(inst_f), .pc_if(pc_f), .pc_plus4_if(pc_p4_f),
        .inst_id(inst_d), .pc_id(pc_d), .pc_plus4_id(pc_p4_d)
    );

    // 2. Decode Stage
    decode_cycle u_decode (
        .clk(clk), .rst(rst), .reg_write_w(reg_we_w), .rd_w(rd_w),
        .instr_d(inst_d), .result_w(final_res_w), .pc_in(pc_d), .pc_plus_4_in(pc_p4_d),
        .imm_ext_d(imm_d), .read_data_1_d(rd1_d), .read_data_2_d(rd2_d),
        .rs1_d(rs1_d), .rs2_d(rs2_d), .rd_d(rd_d),
        .reg_write_d(reg_we_d), .mem_write_d(mem_we_d), .jump_d(jump_d),
        .branch_d(br_d), .alu_src_d(alu_src_d), .result_src_d(res_src_d), .alu_control_d(alu_ctrl_d)
    );

    // Pipeline Reg: ID -> EX
    reg_id_ex u_reg_id_ex (
        .clk(clk), .rst_n(rst), .flush(flush_e),
        .reg_we_id(reg_we_d), .mem_we_id(mem_we_d), .alu_src_id(alu_src_d),
        .jump_id(jump_d), .branch_id(br_d), .res_src_id(res_src_d), .alu_ctrl_id(alu_ctrl_d),
        .rdata1_id(rd1_d), .rdata2_id(rd2_d), .pc_id(pc_d), .pc_plus4_id(pc_p4_d), .imm_id(imm_d),
        .rs1_id(rs1_d), .rs2_id(rs2_d), .rd_id(rd_d),
        .reg_we_ex(reg_we_e), .mem_we_ex(mem_we_e), .alu_src_ex(alu_src_e),
        .jump_ex(jump_e), .branch_ex(br_e), .res_src_ex(res_src_e), .alu_ctrl_ex(alu_ctrl_e),
        .rdata1_ex(rd1_e), .rdata2_ex(rd2_e), .pc_ex(pc_e), .pc_plus4_ex(pc_p4_e), .imm_ex(imm_e),
        .rs1_ex(rs1_e), .rs2_ex(rs2_e), .rd_ex(rd_e)
    );

    // 3. Execute Stage
    execute_cycle u_execute (
        .forward_a_e(fwd_a_e), .forward_b_e(fwd_b_e),
        .jump_e(jump_e), .branch_e(br_e), .alu_src_e(alu_src_e), .alu_control_e(alu_ctrl_e),
        .alu_result_m(alu_res_m), .read_data_1_e(rd1_e), .read_data_2_e(rd2_e),
        .imm_ext_e(imm_e), .pc_e(pc_e), .pc_plus_4_e(pc_p4_e),
        .result_w(final_res_w), .rd_e(rd_e),
        .pc_target_e(pc_target_e), .alu_result_e(alu_res_e), .write_data_e(wdata_e), .pc_src_e(pc_sel_e)
    );

    // Pipeline Reg: EX -> MEM
    reg_ex_mem u_reg_ex_mem (
        .clk(clk), .rst_n(rst),
        .reg_we_ex(reg_we_e), .mem_we_ex(mem_we_e), .res_src_ex(res_src_e),
        .alu_res_ex(alu_res_e), .wdata_ex(wdata_e), .pc_plus4_ex(pc_p4_e), .rd_ex(rd_e),
        .reg_we_mem(reg_we_m), .mem_we_mem(mem_we_m), .res_src_mem(res_src_m),
        .alu_res_mem(alu_res_m), .wdata_mem(wdata_m), .pc_plus4_mem(pc_p4_m), .rd_mem(rd_m)
    );

    // 4. Memory Stage
    memory_cycle u_memory (
        .clk(clk), .rst(rst), .mem_write_m(mem_we_m),
        .alu_result_m(alu_res_m), .write_data_m(wdata_m), .read_data_m(rdata_m)
    );

    // Pipeline Reg: MEM -> WB
    reg_mem_wb u_reg_mem_wb (
        .clk(clk), .rst_n(rst),
        .reg_we_mem(reg_we_m), .res_src_mem(res_src_m),
        .alu_res_mem(alu_res_m), .rdata_mem(rdata_m), .pc_plus4_mem(pc_p4_m), .rd_mem(rd_m),
        .reg_we_wb(reg_we_w), .res_src_wb(res_src_w),
        .alu_res_wb(alu_res_w), .rdata_wb(rdata_w), .pc_plus4_wb(pc_p4_w), .rd_wb(rd_w)
    );

    // 5. Writeback Stage
    writeback_cycle u_writeback (
        .result_src_w(res_src_w), .alu_result_w(alu_res_w),
        .read_data_w(rdata_w), .pc_plus_4_w(pc_p4_w), .result_w(final_res_w)
    );

    // --- Hazard Unit ---
    hazard_unit u_hazard (
        .rst(rst), .reg_write_w(reg_we_w), .reg_write_m(reg_we_m), .pc_src_e(pc_sel_e),
        .rd_m(rd_m), .rd_w(rd_w), .rs1_e(rs1_e), .rs2_e(rs2_e), .rd_e(rd_e), .rs1_d(rs1_d), .rs2_d(rs2_d),
        .result_src_e(res_src_e), .forward_a_e(fwd_a_e), .forward_b_e(fwd_b_e),
        .stall_f(stall_f), .stall_d(stall_d), .flush_e(flush_e), .flush_d(flush_d)
    );

endmodule