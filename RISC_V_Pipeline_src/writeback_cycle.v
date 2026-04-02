// =============================================================================
// File: writeback_cycle.v
// =============================================================================
module writeback_cycle (
    input  wire [1:0]  result_src_w,
    input  wire [31:0] alu_result_w, read_data_w, pc_plus_4_w,
    output wire [31:0] result_w
);
    // 00: ALU result | 01: Memory read data | 10: PC + 4
    mux_3x1 u_res_mux (
        .d0(alu_result_w), 
        .d1(read_data_w), 
        .d2(pc_plus_4_w),
        .sel(result_src_w), 
        .y(result_w)
    );
endmodule