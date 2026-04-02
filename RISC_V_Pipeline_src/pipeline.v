// =============================================================================
// File: pipeline.v
// Description: Pipeline Registers for RISC-V Processor
// =============================================================================

// Stage 1: Fetch -> Decode
module reg_if_id (
    input  wire        clk, rst_n, flush, hold_n,
    input  wire [31:0] inst_if, pc_if, pc_plus4_if,
    output wire [31:0] inst_id, pc_id, pc_plus4_id
);
    reg [31:0] inst_q, pc_q, pc_plus4_q;

    always @(posedge clk) begin
        if (!rst_n || flush) begin
            inst_q      <= 32'b0;
            pc_q        <= 32'b0;
            pc_plus4_q  <= 32'b0;
        end else if (hold_n) begin
            inst_q      <= inst_if;
            pc_q        <= pc_if;
            pc_plus4_q  <= pc_plus4_if;
        end
    end

    assign inst_id      = inst_q;
    assign pc_id        = pc_q;
    assign pc_plus4_id  = pc_plus4_q;
endmodule 

// Stage 2: Decode -> Execute
module reg_id_ex (
    input  wire        clk, rst_n, flush,
    input  wire        reg_we_id, mem_we_id, alu_src_id, jump_id, branch_id,
    input  wire [1:0]  res_src_id,
    input  wire [3:0]  alu_ctrl_id,
    input  wire [31:0] rdata1_id, rdata2_id, pc_id, pc_plus4_id, imm_id, // <-- Khai báo là imm_id
    input  wire [4:0]  rs1_id, rs2_id, rd_id, 
    
    output wire        reg_we_ex, mem_we_ex, alu_src_ex, jump_ex, branch_ex,
    output wire [1:0]  res_src_ex,
    output wire [3:0]  alu_ctrl_ex,
    output wire [31:0] rdata1_ex, rdata2_ex, pc_ex, pc_plus4_ex, imm_ex,
    output wire [4:0]  rs1_ex, rs2_ex, rd_ex
);  
    reg rwe_q, mwe_q, asel_q, j_q, br_q;
    reg [1:0] rsrc_q;
    reg [3:0] actrl_q;
    reg [31:0] d1_q, d2_q, p_q, p4_q, imm_q;
    reg [4:0] s1_q, s2_q, d_q;

    always @(posedge clk) begin
        if (!rst_n || flush) begin
            {rwe_q, mwe_q, asel_q, j_q, br_q, rsrc_q, actrl_q} <= 13'b0;
            {d1_q, d2_q, p_q, p4_q, imm_q} <= 160'b0;
            {s1_q, s2_q, d_q} <= 15'b0;
        end else begin
            rwe_q <= reg_we_id; mwe_q <= mem_we_id; asel_q <= alu_src_id;
            j_q   <= jump_id;   br_q  <= branch_id; rsrc_q <= res_src_id;
            actrl_q <= alu_ctrl_id;
            d1_q <= rdata1_id; d2_q <= rdata2_id; p_q <= pc_id; 
            p4_q <= pc_plus4_id; 
            imm_q <= imm_id; // <--- ĐÃ FIX Ở ĐÂY
            s1_q <= rs1_id; s2_q <= rs2_id; d_q <= rd_id;
        end
    end

    assign {reg_we_ex, mem_we_ex, alu_src_ex, jump_ex, branch_ex} = {rwe_q, mwe_q, asel_q, j_q, br_q};
    assign res_src_ex = rsrc_q; assign alu_ctrl_ex = actrl_q;
    assign {rdata1_ex, rdata2_ex, pc_ex, pc_plus4_ex, imm_ex} = {d1_q, d2_q, p_q, p4_q, imm_q};
    assign {rs1_ex, rs2_ex, rd_ex} = {s1_q, s2_q, d_q};
endmodule

// Stage 3: Execute -> Memory
module reg_ex_mem (
    input  wire        clk, rst_n,
    input  wire        reg_we_ex, mem_we_ex,
    input  wire [1:0]  res_src_ex, 
    input  wire [31:0] alu_res_ex, wdata_ex, pc_plus4_ex,
    input  wire [4:0]  rd_ex, 
    output wire        reg_we_mem, mem_we_mem,
    output wire [1:0]  res_src_mem,
    output wire [31:0] alu_res_mem, wdata_mem, pc_plus4_mem,
    output wire [4:0]  rd_mem
);
    reg rwe_q, mwe_q;
    reg [1:0] rsrc_q;
    reg [31:0] alu_q, wdat_q, p4_q;
    reg [4:0] rd_q;

    always @(posedge clk) begin
        if (!rst_n) begin
            {rwe_q, mwe_q, rsrc_q} <= 4'b0;
            {alu_q, wdat_q, p4_q}  <= 96'b0;
            rd_q <= 5'b0;
        end else begin
            rwe_q <= reg_we_ex; mwe_q <= mem_we_ex; rsrc_q <= res_src_ex;
            alu_q <= alu_res_ex; wdat_q <= wdata_ex; p4_q <= pc_plus4_ex;
            rd_q <= rd_ex;
        end
    end

    assign {reg_we_mem, mem_we_mem, res_src_mem} = {rwe_q, mwe_q, rsrc_q};
    assign {alu_res_mem, wdata_mem, pc_plus4_mem} = {alu_q, wdat_q, p4_q};
    assign rd_mem = rd_q;
endmodule 

// Stage 4: Memory -> Writeback
module reg_mem_wb (
    input  wire        clk, rst_n,
    input  wire        reg_we_mem, 
    input  wire [1:0]  res_src_mem,
    input  wire [31:0] alu_res_mem, rdata_mem, pc_plus4_mem,
    input  wire [4:0]  rd_mem,
    output wire        reg_we_wb, 
    output wire [1:0]  res_src_wb,
    output wire [31:0] alu_res_wb, rdata_wb, pc_plus4_wb,
    output wire [4:0]  rd_wb
);
    reg rwe_q; 
    reg [1:0] rsrc_q;
    reg [31:0] alu_q, rd_q, p4_q;
    reg [4:0] target_rd_q;

    always @(posedge clk) begin
        if (!rst_n) begin
            rwe_q <= 1'b0; rsrc_q <= 2'b0;
            {alu_q, rd_q, p4_q} <= 96'b0;
            target_rd_q <= 5'b0;
        end else begin
            rwe_q <= reg_we_mem; rsrc_q <= res_src_mem;
            alu_q <= alu_res_mem; rd_q <= rdata_mem; p4_q <= pc_plus4_mem;
            target_rd_q <= rd_mem;
        end
    end

    assign reg_we_wb = rwe_q;
    assign res_src_wb = rsrc_q;
    assign {alu_res_wb, rdata_wb, pc_plus4_wb} = {alu_q, rd_q, p4_q};
    assign rd_wb = target_rd_q;
endmodule