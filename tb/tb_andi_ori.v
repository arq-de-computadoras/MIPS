// tb_andi_ori.v
// Pruebas de andi y ori con bit 15 = 1, extension con ceros (issue #22).
// Usa el testbench base (tb/tb_base.v, issue #13) sobre el procesador completo.
//
// Que se comprueba
//   andi y ori extienden el inmediato CON CEROS (ExtOp = 1). Todos los
//   inmediatos de esta prueba tienen el bit 15 en 1, que es el caso donde la
//   extension con ceros y la extension con signo dan resultados distintos:
//     con ceros: 0x8000 -> 0x00008000     con signo: 0x8000 -> 0xFFFF8000
//   Los registros fuente tienen bits en 1 en su mitad alta, asi un error de
//   extension se nota en los 16 bits altos del resultado.
//
// Programa (mem/tests/andi_ori.hex)
//                                                 resultado   (si se extendiera con signo)
//   0x00: andi $t2, $t0, 0x8000   0x310A8000      0x00008000  (0xFFFF8000)
//   0x04: andi $t3, $t1, 0xF0F0   0x312BF0F0      0x00005070  (0x12345070)
//   0x08: ori  $t4, $zero, 0x8000 0x340C8000      0x00008000  (0xFFFF8000)
//   0x0C: ori  $t5, $t1, 0xFFFF   0x352DFFFF      0x1234FFFF  (0xFFFFFFFF)
//   0x10: beq $zero, $zero, -1    0x1000FFFF      fin del programa
//
// Estado inicial
//   Registros (mem/tests/andi_ori_regs.hex): $t0 = 0xFFFFFFFF, $t1 = 0x12345678
//   Memoria de datos: mem/dmem_init.hex (no se usa)
//
// Correr:
//   ./scripts/run_all.sh andi_ori   |   .\scripts\run_all.ps1 andi_ori

`timescale 1ns/1ps

module tb_andi_ori;

    tb_base #(
        .TEST_NAME ("tb_andi_ori"),
        .IMEM_FILE ("mem/tests/andi_ori.hex"),
        .REGS_FILE ("mem/tests/andi_ori_regs.hex"),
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

    initial begin
        tb.start;                                   // reset: PC = 0, instruccion 0 en curso

        tb.section("Estado inicial");
        tb.check_pc(32'h0000_0000);
        tb.check_reg(8, 32'hFFFF_FFFF);             // $t0
        tb.check_reg(9, 32'h1234_5678);             // $t1

        // --------------------------------------------------------------
        tb.section("0x00: andi $t2, $t0, 0x8000");
        tb.check_value("instruccion", tb.dut.instruction, 32'h310A_8000);
        tb.check_ctrl_of("andi");
        tb.check_value("ExtOp (1 = con ceros)", {31'd0, tb.dut.ExtOp}, 32'd1);
        tb.check_value("imm32", tb.dut.imm32, 32'h0000_8000);          // no 0xFFFF8000
        tb.check_value("alu_b (Mux2 = imm32)", tb.dut.alu_b, 32'h0000_8000);
        tb.check_value("alu_result", tb.dut.alu_result, 32'h0000_8000);
        tb.check_value("write_reg (Mux1 = rt)", {27'd0, tb.dut.write_reg}, 32'd10);
        tb.step(1);
        tb.check_reg(10, 32'h0000_8000);            // $t2
        tb.check_pc(32'h0000_0004);

        // --------------------------------------------------------------
        tb.section("0x04: andi $t3, $t1, 0xF0F0");
        tb.check_value("instruccion", tb.dut.instruction, 32'h312B_F0F0);
        tb.check_ctrl_of("andi");
        tb.check_value("imm32", tb.dut.imm32, 32'h0000_F0F0);
        tb.check_value("alu_result", tb.dut.alu_result, 32'h0000_5070);
        tb.step(1);
        tb.check_reg(11, 32'h0000_5070);            // $t3
        tb.check_pc(32'h0000_0008);

        // --------------------------------------------------------------
        tb.section("0x08: ori $t4, $zero, 0x8000");
        tb.check_value("instruccion", tb.dut.instruction, 32'h340C_8000);
        tb.check_ctrl_of("ori");
        tb.check_value("ExtOp (1 = con ceros)", {31'd0, tb.dut.ExtOp}, 32'd1);
        tb.check_value("imm32", tb.dut.imm32, 32'h0000_8000);
        tb.check_value("alu_result", tb.dut.alu_result, 32'h0000_8000);
        tb.step(1);
        tb.check_reg(12, 32'h0000_8000);            // $t4
        tb.check_pc(32'h0000_000C);

        // --------------------------------------------------------------
        tb.section("0x0C: ori $t5, $t1, 0xFFFF");
        tb.check_value("instruccion", tb.dut.instruction, 32'h352D_FFFF);
        tb.check_ctrl_of("ori");
        tb.check_value("imm32", tb.dut.imm32, 32'h0000_FFFF);          // no 0xFFFFFFFF
        tb.check_value("alu_result", tb.dut.alu_result, 32'h1234_FFFF);
        tb.step(1);
        tb.check_reg(13, 32'h1234_FFFF);            // $t5
        tb.check_pc(32'h0000_0010);

        // --------------------------------------------------------------
        tb.section("0x10: beq $zero, $zero, -1 (fin)");
        tb.step(2);
        tb.check_pc(32'h0000_0010);
        tb.check_reg(8, 32'hFFFF_FFFF);             // los operandos no cambiaron
        tb.check_reg(9, 32'h1234_5678);
        tb.check_reg(0, 32'd0);

        tb.show_state;
        tb.finish;
    end

endmodule
