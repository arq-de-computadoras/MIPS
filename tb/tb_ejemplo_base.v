// tb_ejemplo_base.v
// Ejemplo y plantilla de una prueba que usa tb/tb_base.v (issue #13).
// Copien este archivo para cada prueba por instruccion y cambien:
//   1. El nombre del modulo y TEST_NAME (= nombre del archivo sin .v)
//   2. Los archivos de estado inicial en mem/tests/
//   3. Los pasos y las revisiones del bloque initial
//
// Programa (mem/tests/ejemplo_base.hex):
//   0x00: add $t2, $t0, $t1      $t0 = 5, $t1 = 3  ->  $t2 = 8
//   0x04: sw  $t2, 4($zero)      Mem[0x04] = 8
//   0x08: lw  $t3, 0($zero)      Mem[0x00] = 500   ->  $t3 = 500
//   0x0C: beq $zero, $zero, -1   salta a si misma (fin del programa)
//
// Estado inicial: mem/tests/ejemplo_base_regs.hex y mem/tests/ejemplo_base_dmem.hex
//
// Correr con los scripts del repo:
//   ./scripts/run_all.sh ejemplo_base   |   .\scripts\run_all.ps1 ejemplo_base

`timescale 1ns/1ps

module tb_ejemplo_base;

    tb_base #(
        .TEST_NAME ("tb_ejemplo_base"),
        .IMEM_FILE ("mem/tests/ejemplo_base.hex"),
        .REGS_FILE ("mem/tests/ejemplo_base_regs.hex"),
        .DMEM_FILE ("mem/tests/ejemplo_base_dmem.hex")
    ) tb ();

    initial begin
        tb.start;                               // reset: PC = 0, instruccion 0 en curso

        tb.section("Estado inicial");
        tb.check_pc(32'h0000_0000);
        tb.check_reg(8, 32'd5);                 // $t0
        tb.check_reg(9, 32'd3);                 // $t1
        tb.check_mem(32'h0, 32'd500);

        tb.section("0x00: add $t2, $t0, $t1");
        tb.check_ctrl_of("add");                // antes de ejecutarla
        tb.step(1);
        tb.check_reg(10, 32'd8);                // $t2 = 5 + 3
        tb.check_pc(32'h0000_0004);

        tb.section("0x04: sw $t2, 4($zero)");
        tb.check_ctrl_of("sw");
        tb.check_value("alu_result (direccion)", tb.dut.alu_result, 32'h0000_0004);
        tb.step(1);
        tb.check_mem(32'h4, 32'd8);
        tb.check_pc(32'h0000_0008);

        tb.section("0x08: lw $t3, 0($zero)");
        tb.check_ctrl_of("lw");
        tb.step(1);
        tb.check_reg(11, 32'd500);              // $t3 = Mem[0x00]
        tb.check_pc(32'h0000_000C);

        tb.section("0x0C: beq $zero, $zero, -1 (fin)");
        tb.check_ctrl_of("beq");
        tb.step(3);
        tb.check_pc(32'h0000_000C);             // se queda en la misma direccion
        tb.check_reg(0, 32'd0);                 // $zero nunca cambia

        tb.show_state;                          // opcional: imprime PC y registros
        tb.finish;
    end

endmodule
