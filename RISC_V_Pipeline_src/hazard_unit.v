// =============================================================================
// File: hazard_unit.v
// =============================================================================
module hazard_unit (
    input  wire       rst, reg_write_w, reg_write_m, pc_src_e,
    input  wire [4:0] rd_m, rd_w, rs1_e, rs2_e, rd_e, rs1_d, rs2_d,
    input  wire [1:0] result_src_e,
    
    output reg  [1:0] forward_a_e, forward_b_e,
    output wire       stall_f, stall_d, flush_e, flush_d
);
    wire load_use_stall;

    // --- 1. Data Hazard: Forwarding Logic ---
    // Toán hạng A
    always @(*) begin
        if (!rst) forward_a_e = 2'b00; // <--- ĐÃ SỬA Ở ĐÂY
        else if ((rs1_e == rd_m) && reg_write_m && (rs1_e != 5'b0)) 
            forward_a_e = 2'b10; // Lấy từ MEM
        else if ((rs1_e == rd_w) && reg_write_w && (rs1_e != 5'b0)) 
            forward_a_e = 2'b01; // Lấy từ WB
        else 
            forward_a_e = 2'b00;
    end

    // Toán hạng B
    always @(*) begin
        if (!rst) forward_b_e = 2'b00; // <--- ĐĐÃ SỬA Ở ĐÂY
        else if ((rs2_e == rd_m) && reg_write_m && (rs2_e != 5'b0)) 
            forward_b_e = 2'b10; // Lấy từ MEM
        else if ((rs2_e == rd_w) && reg_write_w && (rs2_e != 5'b0)) 
            forward_b_e = 2'b01; // Lấy từ WB
        else 
            forward_b_e = 2'b00;
    end

    // --- 2. Load-Use Hazard: Stall Logic ---
    // result_src_e[0] == 1 báo hiệu lệnh đang ở Execute là lệnh Load
    assign load_use_stall = result_src_e[0] & ((rs1_d == rd_e) || (rs2_d == rd_e));

    // Gán tín hiệu Stall
    assign stall_f = load_use_stall;
    assign stall_d = load_use_stall;

    // --- 3. Control Hazard: Flush Logic ---
    assign flush_d = pc_src_e;                     // Xóa lệnh sai khi rẽ nhánh
    assign flush_e = load_use_stall | pc_src_e;    // Chèn bóng (bubble) khi Load-use hoặc rẽ nhánh
endmodule