// tb_lw_sw.v
// Pruebas de lw y sw: direccion calculada y contenido de memoria (issue #23).
// Usa el testbench base (tb/tb_base.v, issue #13) sobre el procesador completo.
//
// Que se comprueba
//   - La direccion de byte = registro base + desplazamiento extendido con signo
//     (alu_result), incluido un desplazamiento negativo.
//   - sw: la memoria antes y despues de escribir, y que no escribe registros.
//   - lw: el dato leido de memoria (mem_read_data) llega al registro por Mux3.
//   - Un lw que lee lo que guardo un sw anterior (escritura y lectura juntas).
//
// Programa (mem/tests/lw_sw.hex), con $s0 = 0x20 como base
//   0x00: sw $t1, 0($s0)     0xAE090000   Mem[0x20] = 0xCAFEBABE
//   0x04: lw $t2, 4($s0)     0x8E0A0004   $t2 = Mem[0x24] = 0x11223344
//   0x08: lw $t3, -4($s0)    0x8E0BFFFC   $t3 = Mem[0x1C] = 0x55667788
//   0x0C: sw $t3, 8($s0)     0xAE0B0008   Mem[0x28] = 0x55667788
//   0x10: lw $t4, 0($s0)     0x8E0C0000   $t4 = Mem[0x20] = 0xCAFEBABE
//   0x14: beq $zero, $zero, -1            fin del programa
//
// Estado inicial
//   Registros (mem/tests/lw_sw_regs.hex): $s0 = 0x20, $t1 = 0xCAFEBABE
//   Memoria   (mem/tests/lw_sw_dmem.hex): Mem[0x1C] = 0x55667788,
//             Mem[0x24] = 0x11223344; Mem[0x20] y Mem[0x28] en 0
//
// Correr:
//   ./scripts/run_all.sh lw_sw   |   .\scripts\run_all.ps1 lw_sw

`timescale 1ns/1ps

module tb_lw_sw;

    tb_base #(
        .TEST_NAME ("tb_lw_sw"),
        .IMEM_FILE ("mem/tests/lw_sw.hex"),
        .REGS_FILE ("mem/tests/lw_sw_regs.hex"),
        .DMEM_FILE ("mem/tests/lw_sw_dmem.hex")
    ) tb ();

    // Copias de registros y memoria para las formas de onda: los arreglos
    // (regs y mem) no se guardan en el .vcd, estas senales si.
    wire [31:0] reg_s0   = tb.dut.u_regfile.regs[16];
    wire [31:0] reg_t1   = tb.dut.u_regfile.regs[9];
    wire [31:0] reg_t2   = tb.dut.u_regfile.regs[10];
    wire [31:0] reg_t3   = tb.dut.u_regfile.regs[11];
    wire [31:0] reg_t4   = tb.dut.u_regfile.regs[12];
    wire [31:0] mem_01C = tb.dut.u_dmem.mem[7];
    wire [31:0] mem_020 = tb.dut.u_dmem.mem[8];
    wire [31:0] mem_024 = tb.dut.u_dmem.mem[9];
    wire [31:0] mem_028 = tb.dut.u_dmem.mem[10];

    initial begin
        tb.start;                                   // reset: PC = 0, instruccion 0 en curso

        tb.section("Estado inicial");
        tb.check_pc(32'h0000_0000);
        tb.check_reg(16, 32'h0000_0020);            // $s0 = base
        tb.check_reg(9,  32'hCAFE_BABE);            // $t1
        tb.check_mem(32'h1C, 32'h5566_7788);
        tb.check_mem(32'h20, 32'h0000_0000);
        tb.check_mem(32'h24, 32'h1122_3344);
        tb.check_mem(32'h28, 32'h0000_0000);

        // --------------------------------------------------------------
        tb.section("0x00: sw $t1, 0($s0)");
        tb.check_value("instruccion", tb.dut.instruction, 32'hAE09_0000);
        tb.check_ctrl_of("sw");
        tb.check_value("imm32", tb.dut.imm32, 32'h0000_0000);
        tb.check_value("alu_result (direccion)", tb.dut.alu_result, 32'h0000_0020);
        tb.check_value("read_data2 (dato a guardar)", tb.dut.read_data2, 32'hCAFE_BABE);
        tb.check_mem(32'h20, 32'h0000_0000);        // antes del flanco
        tb.step(1);
        tb.check_mem(32'h20, 32'hCAFE_BABE);        // despues del flanco
        tb.check_reg(9, 32'hCAFE_BABE);             // sw no escribe registros
        tb.check_pc(32'h0000_0004);

        // --------------------------------------------------------------
        tb.section("0x04: lw $t2, 4($s0)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h8E0A_0004);
        tb.check_ctrl_of("lw");
        tb.check_value("imm32", tb.dut.imm32, 32'h0000_0004);
        tb.check_value("alu_result (direccion)", tb.dut.alu_result, 32'h0000_0024);
        tb.check_value("mem_read_data", tb.dut.mem_read_data, 32'h1122_3344);
        tb.check_value("write_data (Mux3 = memoria)", tb.dut.write_data, 32'h1122_3344);
        tb.check_value("write_reg (Mux1 = rt)", {27'd0, tb.dut.write_reg}, 32'd10);
        tb.step(1);
        tb.check_reg(10, 32'h1122_3344);            // $t2
        tb.check_pc(32'h0000_0008);

        // --------------------------------------------------------------
        tb.section("0x08: lw $t3, -4($s0) (desplazamiento negativo)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h8E0B_FFFC);
        tb.check_ctrl_of("lw");
        tb.check_value("imm32", tb.dut.imm32, 32'hFFFF_FFFC);          // -4
        tb.check_value("alu_result (direccion)", tb.dut.alu_result, 32'h0000_001C);
        tb.check_value("mem_read_data", tb.dut.mem_read_data, 32'h5566_7788);
        tb.step(1);
        tb.check_reg(11, 32'h5566_7788);            // $t3
        tb.check_pc(32'h0000_000C);

        // --------------------------------------------------------------
        tb.section("0x0C: sw $t3, 8($s0)");
        tb.check_value("instruccion", tb.dut.instruction, 32'hAE0B_0008);
        tb.check_ctrl_of("sw");
        tb.check_value("alu_result (direccion)", tb.dut.alu_result, 32'h0000_0028);
        tb.check_mem(32'h28, 32'h0000_0000);
        tb.step(1);
        tb.check_mem(32'h28, 32'h5566_7788);
        tb.check_mem(32'h24, 32'h1122_3344);        // la palabra vecina no cambia
        tb.check_pc(32'h0000_0010);

        // --------------------------------------------------------------
        tb.section("0x10: lw $t4, 0($s0) (lee lo que guardo sw)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h8E0C_0000);
        tb.check_ctrl_of("lw");
        tb.check_value("alu_result (direccion)", tb.dut.alu_result, 32'h0000_0020);
        tb.check_value("mem_read_data", tb.dut.mem_read_data, 32'hCAFE_BABE);
        tb.step(1);
        tb.check_reg(12, 32'hCAFE_BABE);            // $t4
        tb.check_pc(32'h0000_0014);

        // --------------------------------------------------------------
        tb.section("0x14: beq $zero, $zero, -1 (fin)");
        tb.step(2);
        tb.check_pc(32'h0000_0014);
        tb.check_reg(16, 32'h0000_0020);            // la base no cambio
        tb.check_mem(32'h1C, 32'h5566_7788);

        tb.show_state;
        tb.finish;
    end

endmodule
