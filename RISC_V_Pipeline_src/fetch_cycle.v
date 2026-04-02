// =============================================================================
// File: fetch_cycle.v
// Description: Fetch Stage kết nối với file instruction_memory.v độc lập
// =============================================================================
module fetch_cycle (
    input  wire        clk, rst, en,
    input  wire        pc_src_e,
    input  wire [31:0] pc_target_e,
    output wire [31:0] instr_f, pc_f, pc_plus_4_f
);
    wire [31:0] pc_next;

    // Bộ MUX chọn PC tiếp theo: d0 = PC+4, d1 = Địa chỉ nhảy (Branch/Jump)
    mux_2x1 u_pc_mux (
        .d0(pc_plus_4_f), 
        .d1(pc_target_e),
        .sel(pc_src_e),   
        .y(pc_next)
    );

    // Thanh ghi Program Counter (PC)
    pc_reg u_pc_reg (
        .clk(clk), 
        .rst_n(rst), 
        .en(en),
        .pc_next(pc_next), 
        .pc(pc_f)
    );

    // Bộ cộng tính PC + 4
    rv_adder u_pc_adder (
        .op1(pc_f), 
        .op2(32'h00000004),
        .res(pc_plus_4_f)
    );

    // Gọi module instruction_memory từ file instruction_memory.v của bạn
    instruction_memory u_imem (
        .rst(rst),
        .addr(pc_f),
        .read_data(instr_f)
    );

endmodule

// =============================================================================
// Module phụ trợ: Thanh ghi Program Counter (PC Register)
// =============================================================================
module pc_reg (
    input  wire        clk, rst_n, en,
    input  wire [31:0] pc_next,
    output reg  [31:0] pc
);
    always @(posedge clk) begin
        if (!rst_n) begin
            pc <= 32'h00000000;
        end else if (en) begin
            pc <= pc_next;
        end
    end
endmodule