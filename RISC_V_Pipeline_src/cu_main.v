// =============================================================================
// File: cu_main.v (Main Decoder)
// =============================================================================
module cu_main (
    input  wire [6:0] opcode,
    output reg        reg_we, mem_we, alu_src, jump, branch,
    output reg  [1:0] res_src, alu_op,
    output reg  [2:0] imm_sel
);
    always @(*) begin
        // Khởi tạo giá trị mặc định để tránh chốt (latch)
        {reg_we, mem_we, alu_src, jump, branch} = 5'b00000;
        res_src = 2'b00; 
        alu_op  = 2'b00; 
        imm_sel = 3'b000;

        case (opcode)
            7'b0000011: begin // Load (LW/LB/LH...)
                reg_we = 1'b1; alu_src = 1'b1; res_src = 2'b01;
                imm_sel = 3'b000; alu_op = 2'b00;
            end
            7'b0100011: begin // Store (SW/SB/SH...)
                mem_we = 1'b1; alu_src = 1'b1;
                imm_sel = 3'b001; alu_op = 2'b00;
            end
            7'b0110011: begin // R-type ALU
                reg_we = 1'b1; alu_op = 2'b10;
            end
            7'b0010011: begin // I-type ALU
                reg_we = 1'b1; alu_src = 1'b1; 
                imm_sel = 3'b000; alu_op = 2'b10;
            end
            7'b1100011: begin // Branch
                branch = 1'b1; imm_sel = 3'b010; alu_op = 2'b01;
            end
            7'b1101111: begin // JAL
                reg_we = 1'b1; jump = 1'b1; res_src = 2'b10;
                imm_sel = 3'b011; alu_op = 2'b00;
            end
            7'b1100111: begin // JALR
                reg_we = 1'b1; jump = 1'b1; alu_src = 1'b1; res_src = 2'b10;
                imm_sel = 3'b000; alu_op = 2'b00;
            end
            7'b0110111: begin // LUI
                reg_we = 1'b1; alu_src = 1'b1; 
                imm_sel = 3'b100; alu_op = 2'b11;
            end
            7'b0010111: begin // AUIPC
                reg_we = 1'b1; alu_src = 1'b1; 
                imm_sel = 3'b100; alu_op = 2'b11;
            end
            default: ; // Mặc định giữ nguyên các biến là 0
        endcase
    end
endmodule