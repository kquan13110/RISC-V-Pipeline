// =============================================================================
// File: memory_cycle.v 
// Bao gồm cả module Data Memory
// =============================================================================
module memory_cycle (
    input  wire        clk, rst,
    input  wire        mem_write_m,
    input  wire [31:0] alu_result_m, write_data_m,
    output wire [31:0] read_data_m
);
    data_memory u_dmem (
        .clk        (clk),
        .rst_n      (rst),
        .we         (mem_write_m),
        .addr       (alu_result_m),
        .wdata      (write_data_m),
        .rdata      (read_data_m)
    );
endmodule

module data_memory (
    input  wire        clk, rst_n, we,
    input  wire [31:0] addr, wdata,
    output wire [31:0] rdata 
);
    reg [31:0] ram [0:1023]; // Bộ nhớ 4KB

    // Đọc bất đồng bộ, sử dụng địa chỉ word-aligned
    assign rdata = (!rst_n) ? 32'b0 : ram[addr[31:2]];

    // Ghi đồng bộ
    always @(posedge clk) begin
        if (we) begin
            ram[addr[31:2]] <= wdata;
        end
    end
endmodule