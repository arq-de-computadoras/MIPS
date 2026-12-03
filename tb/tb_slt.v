// tb_slt.v
// Pruebas de slt y de escritura en $zero sobre el procesador completo (issue #19).
//
// Programa (mem/tests/slt.hex):
//   0x00: slt $t2, $t0, $t1      -3 < 2  -> 1   verdadero con un negativo
//   0x04: slt $t3, $t1, $t0      2 < -3  -> 0   falso
//   0x08: slt $t4, $t1, $t1      2 < 2   -> 0   iguales
//   0x0C: slt $t5, $t6, $t7      0x80000000 < 0x7FFFFFFF -> 1   la resta se desborda
//   0x10: add $zero, $t0, $t1    intenta escribir -1 en $zero: debe seguir en 0
//   0x14: add $s0, $zero, $t1    $s0 = 0 + 2 = 2: leer $zero da 0
//   0x18: beq $zero, $zero, -1   fin
//
// Por que estos casos:
//   - Con signo, -3 < 2. Sin signo, 0xFFFFFFFD > 2, asi que los dos primeros casos dan al reves
//     si la ALU comparara sin signo.
//   - 0x80000000 - 0x7FFFFFFF = 0x00000001 con desbordamiento: el bit de signo de la resta es 0,
//     pero el menor de 32 bits si es menor que el mayor. La ALU corrige con sum[31] ^ overflow.
//   - add a $zero lleva RegWrite = 1 y write_reg = 0; el banco de registros debe ignorarlo.
//
// Estado inicial (mem/tests/slt_regs.hex): $t0 = -3, $t1 = 2, $t6 = 0x80000000, $t7 = 0x7FFFFFFF.
// Memoria de datos en 0 (mem/dmem_init.hex); estas instrucciones no la usan.
//
// Correr:  ./scripts/run_all.sh slt --wave   |   .\scripts\run_all.ps1 slt -Wave
// ModelSim: en el Transcript, desde la raiz del repo:  do sim/slt.do

`timescale 1ns/1ps

module tb_slt;

    tb_base #(
        .TEST_NAME ("tb_slt"),
        .IMEM_FILE ("mem/tests/slt.hex"),
        .REGS_FILE ("mem/tests/slt_regs.hex"),
        .DMEM_FILE ("mem/dmem_init.hex")
    ) tb ();

    // Registros visibles en las formas de onda (Icarus no vuelca arreglos)
    wire [31:0] zero = tb.dut.u_regfile.regs[0];
    wire [31:0] t2   = tb.dut.u_regfile.regs[10];
    wire [31:0] t3   = tb.dut.u_regfile.regs[11];
    wire [31:0] t4   = tb.dut.u_regfile.regs[12];
    wire [31:0] t5   = tb.dut.u_regfile.regs[13];
    wire [31:0] s0   = tb.dut.u_regfile.regs[16];

    // Un caso de slt en la direccion pc
    task caso_slt;
        input [8*44:1] titulo;
        input [31:0]   pc;
        input [31:0]   codigo;      // codigo maquina esperado
        input [4:0]    rs, rt, rd;
        input [31:0]   esperado;    // 1 o 0
        reg   [31:0]   a, b;
        begin
            tb.section(titulo);
            a = tb.dut.u_regfile.regs[rs];
            b = tb.dut.u_regfile.regs[rt];
            $display("      PC = 0x%08h  %0s = %0d (0x%08h), %0s = %0d (0x%08h)  ->  %0s = %0d esperado",
                     pc, tb.reg_name(rs), $signed(a), a, tb.reg_name(rt), $signed(b), b, tb.reg_name(rd), esperado);
            tb.check_pc(pc);
            tb.check_value("codigo maquina", tb.dut.instruction, codigo);
            tb.check_ctrl_of("slt");
            tb.check_value("ALUCtrl (slt)", tb.dut.ALUCtrl, 3'b111);
            tb.check_value("alu_result", tb.dut.alu_result, esperado);
            tb.check_value("write_reg (rd)", tb.dut.write_reg, rd);
            tb.step(1);
            tb.check_reg(rd, esperado);
            tb.check_pc(pc + 4);
        end
    endtask

    initial begin
        tb.start;

        tb.section("Estado inicial");
        tb.check_reg(8,  32'hFFFF_FFFD);        // $t0 = -3
        tb.check_reg(9,  32'd2);                // $t1 = 2
        tb.check_reg(14, 32'h8000_0000);        // $t6 = minimo de 32 bits
        tb.check_reg(15, 32'h7FFF_FFFF);        // $t7 = maximo de 32 bits
        tb.check_reg(0,  32'd0);

        caso_slt("slt verdadero con un negativo (-3 < 2)",   32'h00, 32'h0109_502A,  8,  9, 10, 32'd1);
        caso_slt("slt falso (2 < -3)",                       32'h04, 32'h0128_582A,  9,  8, 11, 32'd0);
        caso_slt("slt con iguales (2 < 2)",                  32'h08, 32'h0129_602A,  9,  9, 12, 32'd0);
        caso_slt("slt con desbordamiento (min < max)",       32'h0C, 32'h01CF_682A, 14, 15, 13, 32'd1);

        tb.section("add $zero, $t0, $t1: intento de escribir en $zero");
        tb.check_pc(32'h0000_0010);
        tb.check_value("codigo maquina", tb.dut.instruction, 32'h0109_0020);
        tb.check_ctrl_of("add");                // RegWrite = 1: la instruccion si intenta escribir
        tb.check_value("write_reg ($zero)", tb.dut.write_reg, 5'd0);
        tb.check_value("write_data (-3 + 2 = -1)", tb.dut.write_data, 32'hFFFF_FFFF);
        tb.step(1);
        tb.check_reg(0, 32'd0);                 // $zero sigue en 0
        tb.check_pc(32'h0000_0014);

        tb.section("add $s0, $zero, $t1: leer $zero despues del intento");
        tb.check_value("read_data1 (lectura de $zero)", tb.dut.read_data1, 32'd0);
        tb.step(1);
        tb.check_reg(16, 32'd2);                // $s0 = 0 + 2
        tb.check_pc(32'h0000_0018);

        tb.section("0x18: fin (beq a si misma)");
        tb.step(2);
        tb.check_pc(32'h0000_0018);
        tb.check_reg(10, 32'd1);
        tb.check_reg(11, 32'd0);
        tb.check_reg(13, 32'd1);
        tb.check_reg(0, 32'd0);

        tb.show_state;
        tb.finish;
    end

endmodule
