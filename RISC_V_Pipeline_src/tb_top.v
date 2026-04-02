`timescale 1ns/1ps

module tb_top();
    // 1. Khai báo tín hiệu điều khiển
    reg clk_tb;
    reg rst_n_tb;

    // 2. Khởi tạo Top Module (Tên mới đã được refactor)
    rv32i_core_top dut (
        .clk(clk_tb),
        .rst(rst_n_tb)
    );

    // 3. Khối tạo xung clock (100MHz)
    initial begin
        clk_tb = 0;
        forever #5 clk_tb = ~clk_tb;
    end

    // 4. Khối kịch bản mô phỏng
    // 4. Khối kịch bản mô phỏng
    initial begin
        rst_n_tb = 0; 
        repeat(5) @(posedge clk_tb);
        rst_n_tb = 1; // Thả reset
        
        $display("==================================================");
        $display("      BAT DAU MO PHONG RISC-V PIPELINE            ");
        $display("==================================================");

        // Chờ thanh ghi x12 (a2) đạt giá trị mong muốn
        wait (dut.u_decode.u_register_file.gpr[12] === 32'h17D78400);

        #50;
        $display("==================================================");
        $display("[PASS] Ket qua dung! a2 = 0x%h", dut.u_decode.u_register_file.gpr[12]);
        $display("==================================================");
        $stop;
    end

    // THÊM KHỐI NÀY: Bộ đếm giờ Timeout độc lập
    initial begin
        #2000; // Đợi tối đa 2000ns
        $display("==================================================");
        $display("[FAIL] TIMEOUT! Chay qua 2000ns ma khong ra ket qua.");
        $display("Gia tri hien tai a2 = 0x%h", dut.u_decode.u_register_file.gpr[12]);
        $display("==================================================");
        $stop;
    end

    // 5. Khối Monitor theo dõi biến động tín hiệu
    initial begin
        $monitor("Time: %8t | PC: %8h | Lệnh(Instr): %8h | a0: %8h | a1: %8h | a2: %8h", 
                 $time, 
                 dut.pc_f,
                 dut.u_fetch.instr_f, // THÊM DÒNG NÀY VÀO ĐỂ SOI LỆNH
                 dut.u_decode.u_register_file.gpr[10], 
                 dut.u_decode.u_register_file.gpr[11], 
                 dut.u_decode.u_register_file.gpr[12]);
    end

    // (Tùy chọn) Ghi file waveform .vcd nếu muốn xem trên GTKWave
    // initial begin
    //     $dumpfile("waveform.vcd");
    //     $dumpvars(0, tb_top);
    // end

endmodule