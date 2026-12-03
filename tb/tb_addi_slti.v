// tb_addi_slti.v
// Pruebas de addi y slti con inmediato negativo (issue #21).
// Usa el testbench base (tb/tb_base.v, issue #13) sobre el procesador completo.
//
// Que se comprueba
//   - addi con inmediato negativo: el inmediato de 16 bits se extiende CON SIGNO
//     (ExtOp = 0), asi 0xFFFB llega a la ALU como 0xFFFFFFFB (-5).
//   - slti verdadero y falso, comparando enteros CON SIGNO.
//   - slti con inmediato negativo, verdadero y falso. El caso falso
//     (10 < -2) detecta una extension con ceros por error: con ceros el
//     inmediato valdria 65534 y la comparacion daria 1.
//
// Programa (mem/tests/addi_slti.hex)
//   0x00: addi $t2, $t0, -5      0x210AFFFB   $t2 = 10 + (-5) = 5
//   0x04: addi $t3, $zero, -1    0x200BFFFF   $t3 = -1 (0xFFFFFFFF)
//   0x08: slti $t4, $t1, 4       0x292C0004   -3 < 4   -> $t4 = 1
//   0x0C: slti $t5, $t0, -2      0x290DFFFE   10 < -2  -> $t5 = 0
//   0x10: slti $t6, $t1, -2      0x292EFFFE   -3 < -2  -> $t6 = 1
//   0x14: beq $zero, $zero, -1   0x1000FFFF   fin del programa
//
// Estado inicial
//   Registros (mem/tests/addi_slti_regs.hex): $t0 = 10, $t1 = -3, $t5 = 7
//     ($t5 empieza en 7 para que se vea que slti falso SI escribe un 0)
//   Memoria de datos: mem/dmem_init.hex (no se usa)
//
// Correr:
//   ./scripts/run_all.sh addi_slti   |   .\scripts\run_all.ps1 addi_slti

`timescale 1ns/1ps

module tb_addi_slti;

    tb_base #(
        .TEST_NAME ("tb_addi_slti"),
        .IMEM_FILE ("mem/tests/addi_slti.hex"),
        .REGS_FILE ("mem/tests/addi_slti_regs.hex"),
        .DMEM_FILE ("mem/dmem_init.hex")
    ) tb ();

    // Copias de registros y memoria para las formas de onda: los arreglos
    // (regs y mem) no se guardan en el .vcd, estas senales si.
    wire [31:0] reg_t0   = tb.dut.u_regfile.regs[8];
    wire [31:0] reg_t1   = tb.dut.u_regfile.regs[9];
    wire [31:0] reg_t2   = tb.dut.u_regfile.regs[10];
    wire [31:0] reg_t3   = tb.dut.u_regfile.regs[11];
    wire [31:0] reg_t4   = tb.dut.u_regfile.regs[12];
    wire [31:0] reg_t5   = tb.dut.u_regfile.regs[13];
    wire [31:0] reg_t6   = tb.dut.u_regfile.regs[14];

    initial begin
        tb.start;                                   // reset: PC = 0, instruccion 0 en curso

        tb.section("Estado inicial");
        tb.check_pc(32'h0000_0000);
        tb.check_reg(8,  32'd10);                   // $t0 = 10
        tb.check_reg(9,  32'hFFFF_FFFD);            // $t1 = -3
        tb.check_reg(13, 32'd7);                    // $t5 = 7

        // --------------------------------------------------------------
        tb.section("0x00: addi $t2, $t0, -5 (inmediato negativo)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h210A_FFFB);
        tb.check_ctrl_of("addi");
        tb.check_value("ExtOp (0 = con signo)", {31'd0, tb.dut.ExtOp}, 32'd0);
        tb.check_value("imm32", tb.dut.imm32, 32'hFFFF_FFFB);          // -5
        tb.check_value("alu_b (Mux2 = imm32)", tb.dut.alu_b, 32'hFFFF_FFFB);
        tb.check_value("alu_result", tb.dut.alu_result, 32'd5);
        tb.check_value("write_reg (Mux1 = rt)", {27'd0, tb.dut.write_reg}, 32'd10);
        tb.step(1);
        tb.check_reg(10, 32'd5);                    // $t2 = 5
        tb.check_pc(32'h0000_0004);

        // --------------------------------------------------------------
        tb.section("0x04: addi $t3, $zero, -1");
        tb.check_value("instruccion", tb.dut.instruction, 32'h200B_FFFF);
        tb.check_ctrl_of("addi");
        tb.check_value("imm32", tb.dut.imm32, 32'hFFFF_FFFF);          // -1
        tb.check_value("alu_result", tb.dut.alu_result, 32'hFFFF_FFFF);
        tb.step(1);
        tb.check_reg(11, 32'hFFFF_FFFF);            // $t3 = -1
        tb.check_pc(32'h0000_0008);

        // --------------------------------------------------------------
        tb.section("0x08: slti $t4, $t1, 4 (verdadero)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h292C_0004);
        tb.check_ctrl_of("slti");
        tb.check_value("imm32", tb.dut.imm32, 32'h0000_0004);
        tb.check_value("alu_result (-3 < 4)", tb.dut.alu_result, 32'd1);
        tb.step(1);
        tb.check_reg(12, 32'd1);                    // $t4 = 1
        tb.check_pc(32'h0000_000C);

        // --------------------------------------------------------------
        tb.section("0x0C: slti $t5, $t0, -2 (falso, inm. negativo)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h290D_FFFE);
        tb.check_ctrl_of("slti");
        tb.check_value("ExtOp (0 = con signo)", {31'd0, tb.dut.ExtOp}, 32'd0);
        tb.check_value("imm32", tb.dut.imm32, 32'hFFFF_FFFE);          // -2, no 65534
        tb.check_value("alu_result (10 < -2)", tb.dut.alu_result, 32'd0);
        tb.step(1);
        tb.check_reg(13, 32'd0);                    // $t5 = 0 (antes valia 7)
        tb.check_pc(32'h0000_0010);

        // --------------------------------------------------------------
        tb.section("0x10: slti $t6, $t1, -2 (verdadero, inm. negativo)");
        tb.check_value("instruccion", tb.dut.instruction, 32'h292E_FFFE);
        tb.check_ctrl_of("slti");
        tb.check_value("imm32", tb.dut.imm32, 32'hFFFF_FFFE);
        tb.check_value("alu_result (-3 < -2)", tb.dut.alu_result, 32'd1);
        tb.step(1);
        tb.check_reg(14, 32'd1);                    // $t6 = 1
        tb.check_pc(32'h0000_0014);

        // --------------------------------------------------------------
        tb.section("0x14: beq $zero, $zero, -1 (fin)");
        tb.step(2);
        tb.check_pc(32'h0000_0014);                 // se queda en la misma direccion
        tb.check_reg(8, 32'd10);                    // los operandos no cambiaron
        tb.check_reg(9, 32'hFFFF_FFFD);
        tb.check_reg(0, 32'd0);

        tb.show_state;
        tb.finish;
    end

endmodule
