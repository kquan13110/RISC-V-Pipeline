// =============================================================================
// File: cu_alu.v (ALU Decoder)
// =============================================================================
module cu_alu (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    input  wire [6:0] opcode,
    output reg  [3:0] alu_ctrl
);
    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = 4'b0000; // ADD (Dùng cho Load/Store/JAL/JALR)
            2'b01: alu_ctrl = 4'b0001; // SUB (Dùng cho so sánh Branch)
            
            2'b10: begin // Lệnh ALU R-type / I-type
                case (funct3)
                    3'b000: begin
                        // op[5]=1 là R-type, op[5]=0 là I-type
                        if (opcode[5] && funct7_5) alu_ctrl = 4'b0001; // SUB
                        else                       alu_ctrl = 4'b0000; // ADD
                    end
                    3'b001: alu_ctrl = 4'b1010; // SLL
                    3'b010: alu_ctrl = 4'b0101; // SLT
                    3'b011: alu_ctrl = 4'b0110; // SLTU
                    3'b100: alu_ctrl = 4'b0100; // XOR
                    3'b101: begin
                        if (funct7_5) alu_ctrl = 4'b1011; // SRA
                        else          alu_ctrl = 4'b1100; // SRL
                    end
                    3'b110: alu_ctrl = 4'b0011; // OR
                    3'b111: alu_ctrl = 4'b0010; // AND
                endcase
            end
            
            2'b11: begin // Xử lý riêng cho lệnh Upper Immediate
                if (opcode[5]) alu_ctrl = 4'b1001; // LUI (opcode = 0110111)
                else           alu_ctrl = 4'b1000; // AUIPC (opcode = 0010111)
            end
            default: alu_ctrl = 4'b0000;
        endcase
    end
endmodule