// =============================================================================
// File: reg_file.v
// =============================================================================
module reg_file (
    input  wire        clk, rst_n, we,
    input  wire [4:0]  rs1_addr, rs2_addr, rd_addr,
    input  wire [31:0] rd_data,
    output wire [31:0] rs1_data, rs2_data
);
    reg [31:0] gpr [31:0];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            gpr[i] = 32'h00000000;
        end
    end

    // Write Port (Ghi ở sườn lên clock)
    always @(posedge clk) begin
        if (we && (rd_addr != 5'h00)) begin
            gpr[rd_addr] <= rd_data;
        end
    end

    // Read Ports with Internal Bypassing (đọc cùng chu kỳ đang ghi)
    assign rs1_data = (!rst_n || rs1_addr == 5'h00) ? 32'b0 :
                      ((we && (rs1_addr == rd_addr)) ? rd_data : gpr[rs1_addr]);

    assign rs2_data = (!rst_n || rs2_addr == 5'h00) ? 32'b0 :
                      ((we && (rs2_addr == rd_addr)) ? rd_data : gpr[rs2_addr]);

endmodule