// tb_addsub.v
// Pruebas de add y sub sobre el procesador completo (issue #17).
//
// Programa (mem/tests/addsub.hex):
//   0x00: add $t3, $t0, $t1      7 + 5     = 12   dos positivos
//   0x04: add $t4, $t0, $t2      7 + (-20) = -13  con un negativo, sin desbordamiento
//   0x08: sub $t5, $t0, $t1      7 - 5     = 2    resultado positivo
//   0x0C: sub $t6, $t1, $t0      5 - 7     = -2   resultado negativo
//   0x10: beq $zero, $zero, -1   fin
//
// Estado inicial (mem/tests/addsub_regs.hex): $t0 = 7, $t1 = 5, $t2 = -20 (0xFFFFFFEC).
// Memoria de datos en 0 (mem/dmem_init.hex); estas instrucciones no la usan.
//
// Para cada caso se revisa, antes del flanco: el codigo maquina, los controles (tipo R:
// RegDst = 1, ALUSrc = 0, MemtoReg = 0, RegWrite = 1, MemRead = 0, MemWrite = 0, Branch = 0,
// Jump = 0, ALUOp = 010), ALUCtrl, alu_result y el registro destino. Despues del flanco:
// el registro escrito, que los fuentes no cambien y que el PC avance 4.
//
// Correr:  ./scripts/run_all.sh addsub --wave   |   .\scripts\run_all.ps1 addsub -Wave
// ModelSim: en el Transcript, desde la raiz del repo:  do sim/addsub.do

`timescale 1ns/1ps

module tb_addsub;

    tb_base #(
        .TEST_NAME ("tb_addsub"),
        .IMEM_FILE ("mem/tests/addsub.hex"),
        .REGS_FILE ("mem/tests/addsub_regs.hex"),
        .DMEM_FILE ("mem/dmem_init.hex")
    ) tb ();

    // Registros visibles en las formas de onda (Icarus no vuelca arreglos)
    wire [31:0] t0 = tb.dut.u_regfile.regs[8];
    wire [31:0] t1 = tb.dut.u_regfile.regs[9];
    wire [31:0] t2 = tb.dut.u_regfile.regs[10];
    wire [31:0] t3 = tb.dut.u_regfile.regs[11];
    wire [31:0] t4 = tb.dut.u_regfile.regs[12];
    wire [31:0] t5 = tb.dut.u_regfile.regs[13];
    wire [31:0] t6 = tb.dut.u_regfile.regs[14];

    // Un caso: una instruccion tipo R en la direccion pc
    task caso;
        input [8*40:1] titulo;
        input [8*4:1]  mnem;        // "add" o "sub"
        input [31:0]   pc;
        input [31:0]   codigo;      // codigo maquina esperado
        input [2:0]    alu_ctrl;    // 010 add, 110 sub
        input [4:0]    rs, rt, rd;
        input [31:0]   esperado;
        reg   [31:0]   a, b;
        begin
            tb.section(titulo);
            a = tb.dut.u_regfile.regs[rs];
            b = tb.dut.u_regfile.regs[rt];
            $display("      PC = 0x%08h  %0s = %0d, %0s = %0d  ->  %0s = %0d esperado",
                     pc, tb.reg_name(rs), $signed(a), tb.reg_name(rt), $signed(b), tb.reg_name(rd), $signed(esperado));
            tb.check_pc(pc);
            tb.check_value("codigo maquina", tb.dut.instruction, codigo);
            tb.check_ctrl_of(mnem);
            tb.check_value("ALUCtrl", tb.dut.ALUCtrl, alu_ctrl);
            tb.check_value("alu_result", tb.dut.alu_result, esperado);
            tb.check_value("write_reg (rd)", tb.dut.write_reg, rd);
            tb.step(1);
            tb.check_reg(rd, esperado);
            tb.check_reg(rs, a);                // los fuentes no cambian
            tb.check_reg(rt, b);
            tb.check_pc(pc + 4);
        end
    endtask

    initial begin
        tb.start;

        tb.section("Estado inicial");
        tb.check_reg(8, 32'd7);
        tb.check_reg(9, 32'd5);
        tb.check_reg(10, 32'hFFFF_FFEC);        // -20

        caso("add: dos positivos",            "add", 32'h00, 32'h0109_5820, 3'b010,  8,  9, 11, 32'd12);
        caso("add: con un negativo",          "add", 32'h04, 32'h010A_6020, 3'b010,  8, 10, 12, 32'hFFFF_FFF3); // -13
        caso("sub: resultado positivo",       "sub", 32'h08, 32'h0109_6822, 3'b110,  8,  9, 13, 32'd2);
        caso("sub: resultado negativo",       "sub", 32'h0C, 32'h0128_7022, 3'b110,  9,  8, 14, 32'hFFFF_FFFE); // -2

        tb.section("0x10: fin (beq a si misma)");
        tb.step(2);
        tb.check_pc(32'h0000_0010);
        tb.check_reg(11, 32'd12);               // los resultados se quedan
        tb.check_reg(14, 32'hFFFF_FFFE);
        tb.check_reg(0, 32'd0);

        tb.show_state;
        tb.finish;
    end

endmodule
