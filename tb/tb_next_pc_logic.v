// tb_next_pc_logic.v
// Testbench autoverificable de next_pc_logic (módulo combinacional).
// Casos: avance secuencial, beq tomado con offset positivo y negativo,
// beq no tomado, j, j con bits altos de PC+4 distintos de 0 y prioridad de j.
// Los valores esperados están calculados a mano en los comentarios.

`timescale 1ns/1ps

module tb_next_pc_logic;

    reg  [31:0] pc;
    reg  [25:0] instr_index;
    reg  [31:0] imm32;
    reg         Branch;
    reg         Zero;
    reg         Jump;
    wire [31:0] pc_plus4;
    wire [31:0] next_pc;

    integer errors;
    integer checks;

    next_pc_logic dut (
        .pc         (pc),
        .instr_index(instr_index),
        .imm32      (imm32),
        .Branch     (Branch),
        .Zero       (Zero),
        .Jump       (Jump),
        .pc_plus4   (pc_plus4),
        .next_pc    (next_pc)
    );

    // Aplica entradas, espera a que se propague la lógica y compara (!== detecta 'x')
    task run;
        input [31:0] pc_i;
        input [25:0] idx_i;
        input [31:0] imm_i;
        input        br_i;
        input        z_i;
        input        j_i;
        input [31:0] exp_plus4;
        input [31:0] exp_next;
        input [8*30-1:0] label;
        begin
            pc          = pc_i;
            instr_index = idx_i;
            imm32       = imm_i;
            Branch      = br_i;
            Zero        = z_i;
            Jump        = j_i;
            #1;
            checks = checks + 1;
            if (pc_plus4 === exp_plus4 && next_pc === exp_next)
                $display("PASS  %0s | PC=%h PC+4=%h next=%h",
                         label, pc, pc_plus4, next_pc);
            else begin
                $display("FAIL  %0s | PC=%h PC+4=%h (esp %h) next=%h (esp %h)",
                         label, pc, pc_plus4, exp_plus4, next_pc, exp_next);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_next_pc_logic.vcd");
        $dumpvars(0, tb_next_pc_logic);

        errors = 0;
        checks = 0;

        // 1. Secuencial: 0x10 + 4 = 0x14
        run(32'h00000010, 26'd0, 32'd0, 1'b0, 1'b0, 1'b0,
            32'h00000014, 32'h00000014, "secuencial");

        // 2. beq tomado, offset +3: 0x10+4 = 0x14; 0x14 + (3<<2 = 0xC) = 0x20
        run(32'h00000010, 26'd0, 32'h00000003, 1'b1, 1'b1, 1'b0,
            32'h00000014, 32'h00000020, "beq tomado offset +3");

        // 3. beq tomado, offset -3 (0xFFFFFFFD): 0x20+4 = 0x24; (-3<<2 = -12);
        //    0x24 - 0xC = 0x18
        run(32'h00000020, 26'd0, 32'hFFFFFFFD, 1'b1, 1'b1, 1'b0,
            32'h00000024, 32'h00000018, "beq tomado offset -3");

        // 4. beq no tomado (Branch=1, Zero=0): avanza a PC+4 = 0x14
        run(32'h00000010, 26'd0, 32'h00000003, 1'b1, 1'b0, 1'b0,
            32'h00000014, 32'h00000014, "beq no tomado (Zero=0)");

        // 5. Zero=1 pero Branch=0 (no es beq): avanza a PC+4 = 0x14
        run(32'h00000010, 26'd0, 32'h00000003, 1'b0, 1'b1, 1'b0,
            32'h00000014, 32'h00000014, "Zero=1 sin Branch");

        // 6. j: PC+4 = 0xC (bits altos 0); {0000, 0x10 en 26 bits, 00} = 0x40
        run(32'h00000008, 26'h0000010, 32'd0, 1'b0, 1'b0, 1'b1,
            32'h0000000C, 32'h00000040, "j (bits altos 0)");

        // 7. j con PC = 0x0FFFFFFC: PC+4 = 0x10000000 -> bits altos = 1
        //    destino = {1, 0x10, 00} = 0x10000040
        //    (si se usaran los bits de PC en vez de PC+4, saldría 0x00000040)
        run(32'h0FFFFFFC, 26'h0000010, 32'd0, 1'b0, 1'b0, 1'b1,
            32'h10000000, 32'h10000040, "j bits altos de PC+4");

        // 8. Prioridad: Jump=1 con Branch=1 y Zero=1 -> gana j (0x40)
        run(32'h00000008, 26'h0000010, 32'h00000003, 1'b1, 1'b1, 1'b1,
            32'h0000000C, 32'h00000040, "Jump con prioridad");

        $display("-----------------------------------------");
        if (errors == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", checks, checks);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", errors, checks);
        $finish;
    end

    // Evita que la simulación se cuelgue si algo falla
    initial begin
        #1000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
