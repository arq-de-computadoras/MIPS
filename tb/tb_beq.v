// tb_beq.v
// Pruebas de beq tomado y no tomado (issue #24).
// Usa el testbench base (tb/tb_base.v, issue #13) sobre el procesador completo.
//
// Que se comprueba
//   - No tomado (rs != rt): Zero = 0 y el siguiente PC es PC + 4.
//   - Tomado (rs == rt): Zero = 1 y el siguiente PC es PC + 4 + 4 * imm
//     (imm extendido con signo). Las instrucciones saltadas no se ejecutan.
//   - Desplazamiento negativo (salto hacia atras) dentro de un ciclo que se
//     repite dos veces y sale con otro beq tomado.
//   - beq no escribe registros ni memoria (RegWrite = 0, MemWrite = 0).
//
// Programa (mem/tests/beq.hex)
//   0x00: beq $t0, $t2, 2      0x110A0002   7 != 3  -> no tomado, PC = 0x04
//   0x04: beq $t0, $t1, 2      0x11090002   7 == 7  -> tomado,    PC = 0x10
//   0x08: addi $s0, $zero, 1   0x20100001   se salta
//   0x0C: addi $s1, $zero, 1   0x20110001   se salta
//   0x10: addi $t3, $t3, 1     0x216B0001   contador del ciclo
//   0x14: beq $t3, $t4, 1      0x116C0001   sale cuando $t3 == 2 -> PC = 0x1C
//   0x18: beq $zero, $zero, -3 0x1000FFFD   hacia atras          -> PC = 0x10
//   0x1C: beq $zero, $zero, -1 0x1000FFFF   fin del programa
//
// Estado inicial
//   Registros (mem/tests/beq_regs.hex): $t0 = 7, $t1 = 7, $t2 = 3, $t4 = 2
//   Memoria de datos: mem/dmem_init.hex (no se usa)
//
// Correr:
//   ./scripts/run_all.sh beq   |   .\scripts\run_all.ps1 beq

`timescale 1ns/1ps

module tb_beq;

    tb_base #(
        .TEST_NAME ("tb_beq"),
        .IMEM_FILE ("mem/tests/beq.hex"),
        .REGS_FILE ("mem/tests/beq_regs.hex"),
        .DMEM_FILE ("mem/dmem_init.hex")
    ) tb ();

    // Copias de registros y memoria para las formas de onda: los arreglos
    // (regs y mem) no se guardan en el .vcd, estas senales si.
    wire [31:0] reg_t0   = tb.dut.u_regfile.regs[8];
    wire [31:0] reg_t1   = tb.dut.u_regfile.regs[9];
    wire [31:0] reg_t2   = tb.dut.u_regfile.regs[10];
    wire [31:0] reg_t3   = tb.dut.u_regfile.regs[11];
    wire [31:0] reg_t4   = tb.dut.u_regfile.regs[12];
    wire [31:0] reg_s0   = tb.dut.u_regfile.regs[16];
    wire [31:0] reg_s1   = tb.dut.u_regfile.regs[17];

    initial begin
        tb.start;                                   // reset: PC = 0, instruccion 0 en curso

        tb.section("Estado inicial");
        tb.check_pc(32'h0000_0000);
        tb.check_reg(8,  32'd7);                    // $t0
        tb.check_reg(9,  32'd7);                    // $t1
        tb.check_reg(10, 32'd3);                    // $t2
        tb.check_reg(12, 32'd2);                    // $t4

        // --------------------------------------------------------------
        tb.section("0x00: beq $t0, $t2, 2 (no tomado)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h110A_0002);
        tb.check_ctrl_of("beq");
        tb.check_value("alu_result (7 - 3)", tb.dut.alu_result, 32'd4);
        tb.check_value("Zero", {31'd0, tb.dut.Zero}, 32'd0);
        tb.check_value("pc_plus4", tb.dut.pc_plus4, 32'h0000_0004);
        tb.check_value("next_pc", tb.dut.next_pc, 32'h0000_0004);
        tb.step(1);
        tb.check_pc(32'h0000_0004);

        // --------------------------------------------------------------
        tb.section("0x04: beq $t0, $t1, 2 (tomado)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h1109_0002);
        tb.check_ctrl_of("beq");
        tb.check_value("imm32", tb.dut.imm32, 32'h0000_0002);
        tb.check_value("alu_result (7 - 7)", tb.dut.alu_result, 32'd0);
        tb.check_value("Zero", {31'd0, tb.dut.Zero}, 32'd1);
        tb.check_value("next_pc (0x04 + 4 + 4*2)", tb.dut.next_pc, 32'h0000_0010);
        tb.step(1);
        tb.check_pc(32'h0000_0010);
        tb.check_reg(16, 32'd0);                    // $s0: la instruccion 0x08 no se ejecuto
        tb.check_reg(17, 32'd0);                    // $s1: la instruccion 0x0C no se ejecuto

        // --------------------------------------------------------------
        tb.section("Ciclo, vuelta 1: 0x10 addi y 0x14 beq no tomado");
        tb.step(1);                                 // addi $t3, $t3, 1
        tb.check_reg(11, 32'd1);
        tb.check_pc(32'h0000_0014);
        tb.check_value("instruccion", tb.dut.instruction, 32'h116C_0001);
        tb.check_value("Zero (1 != 2)", {31'd0, tb.dut.Zero}, 32'd0);
        tb.step(1);
        tb.check_pc(32'h0000_0018);

        // --------------------------------------------------------------
        tb.section("0x18: beq $zero, $zero, -3 (tomado hacia atras)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h1000_FFFD);
        tb.check_ctrl_of("beq");
        tb.check_value("imm32", tb.dut.imm32, 32'hFFFF_FFFD);          // -3
        tb.check_value("Zero", {31'd0, tb.dut.Zero}, 32'd1);
        tb.check_value("next_pc (0x18 + 4 - 12)", tb.dut.next_pc, 32'h0000_0010);
        tb.step(1);
        tb.check_pc(32'h0000_0010);

        // --------------------------------------------------------------
        tb.section("Ciclo, vuelta 2: 0x14 beq tomado (sale)");
        tb.step(1);                                 // addi $t3, $t3, 1
        tb.check_reg(11, 32'd2);
        tb.check_pc(32'h0000_0014);
        tb.check_value("Zero (2 == 2)", {31'd0, tb.dut.Zero}, 32'd1);
        tb.check_value("next_pc (0x14 + 4 + 4*1)", tb.dut.next_pc, 32'h0000_001C);
        tb.step(1);
        tb.check_pc(32'h0000_001C);

        // --------------------------------------------------------------
        tb.section("0x1C: beq $zero, $zero, -1 (fin)");
        tb.step(2);
        tb.check_pc(32'h0000_001C);
        tb.check_reg(8,  32'd7);                    // beq no escribe registros
        tb.check_reg(9,  32'd7);
        tb.check_reg(10, 32'd3);
        tb.check_reg(16, 32'd0);
        tb.check_reg(17, 32'd0);

        tb.show_state;
        tb.finish;
    end

endmodule
