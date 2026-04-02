// =============================================================================
// File: alu_core.v
// =============================================================================
module alu_core (
    input  wire [31:0] src_a, src_b,
    input  wire [3:0]  alu_ctrl,
    output wire        zero,
    output reg  [31:0] alu_res
);
    always @(*) begin
        case(alu_ctrl)
            4'b0000: alu_res = src_a + src_b;           // ADD
            4'b0001: alu_res = src_a - src_b;           // SUB (Gọn hơn cách cộng bù 2)
            4'b0010: alu_res = src_a & src_b;           // AND
            4'b0011: alu_res = src_a | src_b;           // OR
            4'b0100: alu_res = src_a ^ src_b;           // XOR
            
            // So sánh có dấu (SLT) và không dấu (SLTU)
            4'b0101: alu_res = ($signed(src_a) < $signed(src_b)) ? 32'b1 : 32'b0; 
            4'b0110: alu_res = (src_a < src_b) ? 32'b1 : 32'b0; 
            
            4'b1000: alu_res = src_a + src_b;           // AUIPC (Cộng PC và Imm)
            4'b1001: alu_res = src_b;                   // LUI (Đẩy thẳng Imm ra)
            
            // Các phép dịch bit
            4'b1010: alu_res = src_a << src_b[4:0];     // SLL
            4'b1011: alu_res = $signed(src_a) >>> src_b[4:0]; // SRA
            4'b1100: alu_res = src_a >> src_b[4:0];     // SRL
            
            default: alu_res = 32'b0;
        endcase
    end

    // Cờ Zero dùng để xác định nhảy (BEQ)
    assign zero = (alu_res == 32'b0);
endmodule