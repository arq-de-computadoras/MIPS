// tb_humo.v
// Prueba de humo del procesador completo (issue #16).
// Comprueba que todo el datapath funciona junto antes de las pruebas por instruccion:
// el ciclo de la diapositiva 28, con li cambiado por addi, un cuerpo que acumula una
// suma y al final un sw y un lw para pasar tambien por la memoria de datos.
//
// Programa (mem/tests/humo.hex):
//   0x00: addi $t0, $zero, 10     $t0 = 10 (limite)
//   0x04: addi $t1, $zero, 0      $t1 = 0  (contador i)
//   0x08: addi $t2, $zero, 0      $t2 = 0  (suma)
//   loop:
//   0x0C: beq  $t1, $t0, end      si i == 10 termina
//   0x10: add  $t2, $t2, $t1      suma = suma + i
//   0x14: addi $t1, $t1, 1        i = i + 1
//   0x18: j    loop
//   end:
//   0x1C: sw   $t2, 0($zero)      Mem[0x00] = 45
//   0x20: lw   $t3, 0($zero)      $t3 = 45
//   0x24: beq  $zero, $zero, -1   fin
//
// Resultado esperado: $t1 = 10, $t2 = 0 + 1 + ... + 9 = 45, Mem[0x00] = 45, $t3 = 45.
// Llega a 0x24 en 46 instrucciones: 3 addi + 10 vueltas de 4 + beq tomado + sw + lw.
//
// Estado inicial: registros y memoria en 0 (mem/regs_init.hex, mem/dmem_init.hex).
//
// Correr:  ./scripts/run_all.sh humo --wave   |   .\scripts\run_all.ps1 humo -Wave
// ModelSim: en el Transcript, desde la raiz del repo:  do sim/humo.do

`timescale 1ns/1ps

module tb_humo;

    tb_base #(
        .TEST_NAME ("tb_humo"),
        .IMEM_FILE ("mem/tests/humo.hex"),
        .REGS_FILE ("mem/regs_init.hex"),
        .DMEM_FILE ("mem/dmem_init.hex"),
        .MAX_CYCLES(200)
    ) tb ();

    // Registros visibles en las formas de onda (Icarus no vuelca arreglos)
    wire [31:0] t0 = tb.dut.u_regfile.regs[8];
    wire [31:0] t1 = tb.dut.u_regfile.regs[9];
    wire [31:0] t2 = tb.dut.u_regfile.regs[10];
    wire [31:0] t3 = tb.dut.u_regfile.regs[11];

    integer vuelta;

    initial begin
        tb.start;

        tb.section("Estado inicial");
        tb.check_pc(32'h0000_0000);
        tb.check_reg(8, 32'd0);
        tb.check_reg(9, 32'd0);

        tb.section("0x00-0x08: addi (antes li)");
        tb.check_value("instruccion 0x00", tb.dut.instruction, 32'h2008_000A);
        tb.check_ctrl_of("addi");
        tb.step(3);
        tb.check_reg(8, 32'd10);                // $t0 = 10
        tb.check_reg(9, 32'd0);                 // $t1 = 0
        tb.check_reg(10, 32'd0);                // $t2 = 0
        tb.check_pc(32'h0000_000C);

        tb.section("Vuelta 1: beq no tomado, add, addi, j");
        tb.check_ctrl_of("beq");
        tb.check_value("Zero ($t1 - $t0 != 0)", tb.dut.Zero, 32'd0);
        tb.check_value("next_pc", tb.dut.next_pc, 32'h0000_0010);
        tb.step(1);
        tb.check_pc(32'h0000_0010);             // no salto
        tb.check_ctrl_of("add");
        tb.step(1);
        tb.check_reg(10, 32'd0);                // suma = 0 + 0
        tb.check_ctrl_of("addi");
        tb.step(1);
        tb.check_reg(9, 32'd1);                 // i = 1
        tb.check_ctrl_of("j");
        tb.check_value("next_pc (destino de j)", tb.dut.next_pc, 32'h0000_000C);
        tb.step(1);
        tb.check_pc(32'h0000_000C);             // regreso a loop

        tb.section("Vueltas 2 a 10: el contador sube de uno en uno");
        for (vuelta = 2; vuelta <= 10; vuelta = vuelta + 1) begin
            tb.step(4);                         // beq, add, addi, j
            tb.check_reg(9, vuelta);
        end
        tb.check_pc(32'h0000_000C);
        tb.check_reg(10, 32'd45);               // 0 + 1 + ... + 9

        tb.section("Salida: beq tomado con $t1 = $t0 = 10");
        tb.check_value("Zero ($t1 - $t0 = 0)", tb.dut.Zero, 32'd1);
        tb.check_value("next_pc (destino de beq)", tb.dut.next_pc, 32'h0000_001C);
        tb.step(1);
        tb.check_pc(32'h0000_001C);

        tb.section("0x1C: sw $t2, 0($zero)");
        tb.check_ctrl_of("sw");
        tb.step(1);
        tb.check_mem(32'h0, 32'd45);

        tb.section("0x20: lw $t3, 0($zero)");
        tb.check_ctrl_of("lw");
        tb.step(1);
        tb.check_reg(11, 32'd45);
        tb.check_pc(32'h0000_0024);
        tb.check_value("instrucciones hasta el fin", tb.cycle, 32'd46);

        tb.section("0x24: fin (beq a si misma)");
        tb.step(3);
        tb.check_pc(32'h0000_0024);
        tb.check_reg(9, 32'd10);
        tb.check_reg(10, 32'd45);
        tb.check_reg(0, 32'd0);

        tb.show_state;
        tb.finish;
    end

endmodule
