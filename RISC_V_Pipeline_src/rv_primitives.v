// =============================================================================
// File: rv_primitives.v
// Tích hợp các bộ cộng và MUX dùng chung
// =============================================================================

module rv_adder #(parameter WIDTH = 32) (
    input  wire [WIDTH-1:0] op1, op2,
    output wire [WIDTH-1:0] res
);
    assign res = op1 + op2;
endmodule

module mux_2x1 #(parameter WIDTH = 32) (
    input  wire [WIDTH-1:0] d0, d1,
    input  wire             sel,
    output wire [WIDTH-1:0] y
);
    assign y = sel ? d1 : d0;
endmodule

module mux_3x1 #(parameter WIDTH = 32) (
    input  wire [WIDTH-1:0] d0, d1, d2,
    input  wire [1:0]       sel,
    output wire [WIDTH-1:0] y
);
    // Sử dụng chuỗi ternary operator thay vì check == từng bit
    assign y = sel[1] ? d2 : (sel[0] ? d1 : d0);
endmodule