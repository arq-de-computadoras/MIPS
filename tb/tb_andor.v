// tb_andor.v
// Pruebas de and y or sobre el procesador completo (issue #18).
//
// Programa (mem/tests/andor.hex):
//   0x00: and $t3, $t0, $t1      0x0F0F00FF & 0x00FF0F0F = 0x000F000F
//   0x04: or  $t4, $t0, $t1      0x0F0F00FF | 0x00FF0F0F = 0x0FFF0FFF
//   0x08: and $t5, $t0, $zero    = 0: el resultado es 0, Zero = 1, pero no salta (Branch = 0)
//   0x0C: or  $t6, $t1, $zero    = $t1: OR con 0 no cambia el valor
//   0x10: beq $zero, $zero, -1   fin
//
// Los patrones se eligieron para que cada nibble muestre un caso de la tabla de verdad:
//   $t0 = 0000 1111 0000 1111 0000 0000 1111 1111
//   $t1 = 0000 0000 1111 1111 0000 1111 0000 1111
// Hay posiciones con 0/0, 1/0, 0/1 y 1/1, asi que un AND o un OR cambiado se nota.
//
// Estado inicial (mem/tests/andor_regs.hex): $t0 = 0x0F0F00FF, $t1 = 0x00FF0F0F.
// Memoria de datos en 0 (mem/dmem_init.hex); estas instrucciones no la usan.
//
// Correr:  ./scripts/run_all.sh andor --wave   |   .\scripts\run_all.ps1 andor -Wave
// ModelSim: en el Transcript, desde la raiz del repo:  do sim/andor.do

`timescale 1ns/1ps

module tb_andor;

    tb_base #(
        .TEST_NAME ("tb_andor"),
        .IMEM_FILE ("mem/tests/andor.hex"),
        .REGS_FILE ("mem/tests/andor_regs.hex"),
        .DMEM_FILE ("mem/dmem_init.hex")
    ) tb ();

    // Registros visibles en las formas de onda (Icarus no vuelca arreglos)
    wire [31:0] t0 = tb.dut.u_regfile.regs[8];
    wire [31:0] t1 = tb.dut.u_regfile.regs[9];
    wire [31:0] t3 = tb.dut.u_regfile.regs[11];
    wire [31:0] t4 = tb.dut.u_regfile.regs[12];
    wire [31:0] t5 = tb.dut.u_regfile.regs[13];
    wire [31:0] t6 = tb.dut.u_regfile.regs[14];

    // Un caso: una instruccion tipo R en la direccion pc
    task caso;
        input [8*40:1] titulo;
        input [8*4:1]  mnem;        // "and" u "or"
        input [31:0]   pc;
        input [31:0]   codigo;      // codigo maquina esperado
        input [2:0]    alu_ctrl;    // 000 and, 001 or
        input [4:0]    rs, rt, rd;
        input [31:0]   esperado;
        input          zero_esp;    // bandera Zero de la ALU
        reg   [31:0]   a, b;
        begin
            tb.section(titulo);
            a = tb.dut.u_regfile.regs[rs];
            b = tb.dut.u_regfile.regs[rt];
            $display("      PC = 0x%08h  %0s = 0x%08h, %0s = 0x%08h  ->  %0s = 0x%08h esperado",
                     pc, tb.reg_name(rs), a, tb.reg_name(rt), b, tb.reg_name(rd), esperado);
            tb.check_pc(pc);
            tb.check_value("codigo maquina", tb.dut.instruction, codigo);
            tb.check_ctrl_of(mnem);
            tb.check_value("ALUCtrl", tb.dut.ALUCtrl, alu_ctrl);
            tb.check_value("alu_result", tb.dut.alu_result, esperado);
            tb.check_value("Zero", tb.dut.Zero, zero_esp);
            tb.check_value("write_reg (rd)", tb.dut.write_reg, rd);
            tb.check_value("next_pc (PC + 4)", tb.dut.next_pc, pc + 4);
            tb.step(1);
            tb.check_reg(rd, esperado);
            tb.check_reg(rs, a);                // los fuentes no cambian
            tb.check_pc(pc + 4);
        end
    endtask

    initial begin
        tb.start;

        tb.section("Estado inicial");
        tb.check_reg(8, 32'h0F0F_00FF);
        tb.check_reg(9, 32'h00FF_0F0F);

        caso("and: patrones de bits",         "and", 32'h00, 32'h0109_5824, 3'b000, 8, 9, 11, 32'h000F_000F, 1'b0);
        caso("or: patrones de bits",          "or",  32'h04, 32'h0109_6025, 3'b001, 8, 9, 12, 32'h0FFF_0FFF, 1'b0);
        caso("and con $zero: resultado 0",    "and", 32'h08, 32'h0100_6824, 3'b000, 8, 0, 13, 32'h0000_0000, 1'b1);  // Zero = 1 y aun asi PC + 4
        caso("or con $zero: no cambia $t1",   "or",  32'h0C, 32'h0120_7025, 3'b001, 9, 0, 14, 32'h00FF_0F0F, 1'b0);

        tb.section("0x10: fin (beq a si misma)");
        tb.step(2);
        tb.check_pc(32'h0000_0010);
        tb.check_reg(11, 32'h000F_000F);
        tb.check_reg(12, 32'h0FFF_0FFF);
        tb.check_reg(0, 32'd0);

        tb.show_state;
        tb.finish;
    end

endmodule
