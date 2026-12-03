// tb_j.v
// Prueba de j sobre el procesador completo (issue #20).
//
// Programa (mem/tests/j.hex):
//   0x00: addi $t0, $zero, 1     $t0 = 1
//   0x04: j    adelante          salta a 0x18 (index = 6): se brincan 0x08 y 0x0C
//   0x08: addi $t0, $zero, 99    no se ejecuta
//   0x0C: sw   $t0, 0($zero)     no se ejecuta: Mem[0x00] sigue en 0
//   atras:
//   0x10: addi $t2, $zero, 7     $t2 = 7: llego con el j hacia atras
//   0x14: beq  $zero, $zero, -1  fin
//   adelante:
//   0x18: addi $t1, $zero, 5     $t1 = 5: llego con el j hacia adelante
//   0x1C: j    atras             salta hacia atras a 0x10 (index = 4)
//
// Orden de ejecucion: 0x00, 0x04, 0x18, 0x1C, 0x10, 0x14, 0x14, ...
//
// En cada j se revisa, antes del flanco:
//   - los controles (Jump = 1, RegWrite = 0, MemWrite = 0, MemRead = 0, Branch = 0);
//   - que next_pc sea {pc_plus4[31:28], index, 00}, calculado aqui con las senales del
//     procesador, y que coincida con la direccion de la etiqueta.
// Despues del flanco: que el PC llegue a la etiqueta y que ningun registro ni ninguna
// palabra de la memoria de datos haya cambiado.
//
// Los 4 bits altos de PC + 4 aqui siempre valen 0, porque la memoria de instrucciones solo
// llega a 0x3FC. El caso con bits altos distintos de 0 lo cubre tb/tb_next_pc_logic.v.
//
// Estado inicial: registros y memoria en 0 (mem/regs_init.hex, mem/dmem_init.hex).
//
// Correr:  ./scripts/run_all.sh j --wave   |   .\scripts\run_all.ps1 j -Wave
// ModelSim: en el Transcript, desde la raiz del repo:  do sim/j.do

`timescale 1ns/1ps

module tb_j;

    tb_base #(
        .TEST_NAME ("tb_j"),
        .IMEM_FILE ("mem/tests/j.hex"),
        .REGS_FILE ("mem/regs_init.hex"),
        .DMEM_FILE ("mem/dmem_init.hex")
    ) tb ();

    // Registros y memoria visibles en las formas de onda (Icarus no vuelca arreglos)
    wire [31:0] t0   = tb.dut.u_regfile.regs[8];
    wire [31:0] t1   = tb.dut.u_regfile.regs[9];
    wire [31:0] t2   = tb.dut.u_regfile.regs[10];
    wire [31:0] mem0 = tb.dut.u_dmem.mem[0];

    reg  [31:0] regs_antes [0:31];
    reg  [31:0] mem_antes  [0:255];
    integer     k, cambios;

    // Un j en la direccion pc hacia destino
    task caso_j;
        input [8*44:1] titulo;
        input [31:0]   pc;
        input [31:0]   codigo;      // codigo maquina esperado
        input [31:0]   destino;     // direccion de la etiqueta
        reg   [31:0]   formula;
        begin
            tb.section(titulo);
            tb.check_pc(pc);
            tb.check_value("codigo maquina", tb.dut.instruction, codigo);
            tb.check_ctrl_of("j");
            tb.check_value("index (instruction[25:0])", tb.dut.instruction[25:0], destino >> 2);
            formula = {tb.dut.pc_plus4[31:28], tb.dut.instruction[25:0], 2'b00};
            $display("      {pc_plus4[31:28], index, 00} = {0x%h, 0x%07h, 00} = 0x%08h",
                     tb.dut.pc_plus4[31:28], tb.dut.instruction[25:0], formula);
            tb.check_value("next_pc = {pc_plus4[31:28], index, 00}", tb.dut.next_pc, formula);
            tb.check_value("next_pc = etiqueta", tb.dut.next_pc, destino);

            // estado antes del flanco
            for (k = 0; k < 32;  k = k + 1) regs_antes[k] = tb.dut.u_regfile.regs[k];
            for (k = 0; k < 256; k = k + 1) mem_antes[k]  = tb.dut.u_dmem.mem[k];

            tb.step(1);
            tb.check_pc(destino);

            cambios = 0;
            for (k = 0; k < 32;  k = k + 1) if (tb.dut.u_regfile.regs[k] !== regs_antes[k]) cambios = cambios + 1;
            tb.check_value("registros que cambiaron", cambios, 32'd0);
            cambios = 0;
            for (k = 0; k < 256; k = k + 1) if (tb.dut.u_dmem.mem[k] !== mem_antes[k]) cambios = cambios + 1;
            tb.check_value("palabras de memoria que cambiaron", cambios, 32'd0);
        end
    endtask

    initial begin
        tb.start;

        tb.section("0x00: addi $t0, $zero, 1");
        tb.step(1);
        tb.check_reg(8, 32'd1);

        caso_j("j adelante (0x04 -> 0x18)", 32'h04, 32'h0800_0006, 32'h0000_0018);

        tb.section("0x18: addi $t1, $zero, 5");
        tb.step(1);
        tb.check_reg(9, 32'd5);

        caso_j("j atras (0x1C -> 0x10)", 32'h1C, 32'h0800_0004, 32'h0000_0010);

        tb.section("0x10: addi $t2, $zero, 7");
        tb.step(1);
        tb.check_reg(10, 32'd7);

        tb.section("0x14: fin (beq a si misma)");
        tb.step(2);
        tb.check_pc(32'h0000_0014);
        tb.check_reg(8, 32'd1);                 // 0x08 no se ejecuto: no vale 99
        tb.check_mem(32'h0, 32'd0);             // 0x0C no se ejecuto: Mem[0x00] sigue en 0
        tb.check_value("instrucciones ejecutadas", tb.cycle, 32'd7);

        tb.show_state;
        tb.finish;
    end

endmodule
