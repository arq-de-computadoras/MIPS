// tb_pc_imem.v
// Testbench autoverificable: PC + memoria de instrucciones.
// Verifica que con PC = 0, 4, 8 y 12 salgan las 4 instrucciones de
// mem/program.hex, que una posición no cargada devuelva 0 y que el
// reset regrese el PC a 0.
// Ejecutar desde la raíz del repositorio (la ruta mem/ es relativa).

`timescale 1ns/1ps

module tb_pc_imem;

    reg         clk;
    reg         reset;
    wire [31:0] pc_out;
    wire [31:0] next_pc;
    wire [31:0] instruction;

    // Sumador PC+4 (provisional; luego será su propio módulo)
    assign next_pc = pc_out + 32'd4;

    pc dut_pc (
        .clk    (clk),
        .reset  (reset),
        .next_pc(next_pc),
        .pc_out (pc_out)
    );

    instruction_memory #(
        .ADDR_BITS(8),
        .MEM_FILE ("mem/program.hex")
    ) dut_imem (
        .addr       (pc_out),
        .instruction(instruction)
    );

    // Valores esperados (deben coincidir con mem/program.hex)
    reg [31:0] exp_instr [0:3];
    integer errors;
    integer checks;
    integer i;

    // Reloj de 10 ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Comparación con !== para detectar también 'x'
    task check;
        input [31:0] exp_pc;
        input [31:0] exp_in;
        input [8*24-1:0] label;
        begin
            checks = checks + 1;
            if (pc_out === exp_pc && instruction === exp_in)
                $display("PASS  %0s | PC=%h instr=%h", label, pc_out, instruction);
            else begin
                $display("FAIL  %0s | PC=%h (esp %h) instr=%h (esp %h)",
                         label, pc_out, exp_pc, instruction, exp_in);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_pc_imem.vcd");
        $dumpvars(0, tb_pc_imem);

        exp_instr[0] = 32'h20080005;  // addi $t0,$zero,5
        exp_instr[1] = 32'h20090003;  // addi $t1,$zero,3
        exp_instr[2] = 32'h01095020;  // add  $t2,$t0,$t1
        exp_instr[3] = 32'h01095822;  // sub  $t3,$t0,$t1
        errors = 0;
        checks = 0;

        // Reset inicial durante un flanco de subida
        reset = 1'b1;
        @(posedge clk);
        @(negedge clk);
        reset = 1'b0;
        #1;
        check(32'd0, exp_instr[0], "PC=0  (inst 0)");

        // PC = 4, 8, 12: se muestrea tras cada flanco de subida
        for (i = 1; i < 4; i = i + 1) begin
            @(negedge clk);
            #1;
            check(i * 4, exp_instr[i], "avance PC+4");
        end

        // PC = 16: posición no cargada, debe leer 0 (nop)
        @(negedge clk);
        #1;
        check(32'd16, 32'h0000_0000, "posicion sin cargar");

        // Reset a mitad de ejecución: PC vuelve a 0 en el flanco
        reset = 1'b1;
        @(posedge clk);
        #1;
        check(32'd0, exp_instr[0], "reset -> PC=0");
        reset = 1'b0;

        $display("-----------------------------------------");
        if (errors == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", checks, checks);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", errors, checks);
        $finish;
    end

    // Evita que la simulación se cuelgue si algo falla
    initial begin
        #2000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
