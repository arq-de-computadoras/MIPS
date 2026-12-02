// tb_mips_top.v
// Testbench del procesador completo (issue #12). Corre dos programas, cada uno
// en su propia copia de mips_top, y revisa el PC, los registros y la memoria
// después de cada instrucción.
//
//   dut_prog: mem/program.hex (addi, addi, add, sub) con el estado por defecto.
//   dut_conn: mem/tests/top_conexiones.hex, que pasa por todas las conexiones:
//             escritura en rd y en rt, sw y lw del mismo dato, beq tomado y no
//             tomado, j y ori con extensión con ceros. Registros iniciales en
//             mem/tests/exec_regs.hex ($t0 = 5, $t1 = 3) y memoria en
//             mem/tests/dmem_tb.hex (Mem[0x004] = 780).
//
// Durante el ciclo de reset la instrucción 0 ya está en curso y puede escribir;
// en los dos programas la instrucción 0 da el mismo resultado si se repite.

`timescale 1ns/1ps

module tb_mips_top;

    reg clk;
    reg reset;

    integer errors;
    integer checks;

    localparam [4:0] T0 = 5'd8, T1 = 5'd9, T2 = 5'd10, T3 = 5'd11, T4 = 5'd12, T5 = 5'd13;

    mips_top #(
        .IMEM_FILE("mem/program.hex"),
        .DMEM_FILE("mem/dmem_init.hex"),
        .REGS_FILE("mem/regs_init.hex")
    ) dut_prog (
        .clk  (clk),
        .reset(reset)
    );

    mips_top #(
        .IMEM_FILE("mem/tests/top_conexiones.hex"),
        .DMEM_FILE("mem/tests/dmem_tb.hex"),
        .REGS_FILE("mem/tests/exec_regs.hex")
    ) dut_conn (
        .clk  (clk),
        .reset(reset)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check;
        input [31:0]     got;
        input [31:0]     expected;
        input [8*64-1:0] label;
        begin
            checks = checks + 1;
            if (got === expected)
                $display("PASS  %0s | %h", label, got);
            else begin
                $display("FAIL  %0s | %h (esp %h)", label, got, expected);
                errors = errors + 1;
            end
        end
    endtask

    // Deja pasar un flanco de subida (se ejecuta una instrucción) y revisa a mitad de ciclo
    task step;
        begin
            @(posedge clk);
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("tb_mips_top.vcd");
        $dumpvars(0, tb_mips_top);

        errors = 0;
        checks = 0;

        // Reset sincrono durante un flanco
        reset = 1'b1;
        @(posedge clk);
        @(negedge clk);
        reset = 1'b0;

        // Los dos procesadores avanzan con el mismo reloj; se revisan ciclo por ciclo.
        // Las líneas con [conexiones] son del segundo programa.
        $display("--- mem/program.hex y [conexiones] mem/tests/top_conexiones.hex ---");
        check(dut_prog.pc_out, 32'h00, "PC = 0 despues del reset");
        check(dut_prog.instruction, 32'h20080005, "instruccion en 0x00: addi $t0, $zero, 5");
        check(dut_conn.pc_out, 32'h00, "[conexiones] PC = 0 despues del reset");

        step;  // ciclo 1: addi $t0, $zero, 5   |   add $t2, $t0, $t1
        check(dut_prog.u_regfile.regs[T0], 32'd5, "addi $t0, $zero, 5 -> $t0 = 5");
        check(dut_prog.pc_out, 32'h04, "PC = 0x04");
        check(dut_conn.u_regfile.regs[T2], 32'd8, "[conexiones] add -> $t2 = 8 (rd, Mux1)");
        check(dut_conn.pc_out, 32'h04, "[conexiones] PC = 0x04");

        step;  // ciclo 2: addi $t1, $zero, 3   |   sw $t2, 4($zero)
        check(dut_prog.u_regfile.regs[T1], 32'd3, "addi $t1, $zero, 3 -> $t1 = 3");
        check(dut_conn.u_dmem.mem[1], 32'd8, "[conexiones] sw -> Mem[0x004]: 780 -> 8");
        check(dut_conn.pc_out, 32'h08, "[conexiones] PC = 0x08");

        step;  // ciclo 3: add $t2, $t0, $t1    |   lw $t3, 4($zero)
        check(dut_prog.u_regfile.regs[T2], 32'd8, "add $t2, $t0, $t1 -> $t2 = 8");
        check(dut_conn.u_regfile.regs[T3], 32'd8, "[conexiones] lw -> $t3 = 8 (rt, Mux3 = memoria)");
        check(dut_conn.pc_out, 32'h0C, "[conexiones] PC = 0x0C");

        step;  // ciclo 4: sub $t3, $t0, $t1    |   beq $t2, $t3, 1 (tomado)
        check(dut_prog.u_regfile.regs[T3], 32'd2, "sub $t3, $t0, $t1 -> $t3 = 2");
        check(dut_prog.pc_out, 32'h10, "PC = 0x10 al terminar el programa");
        check(dut_conn.pc_out, 32'h14, "[conexiones] beq tomado: PC = 0x14 (salta 0x10)");

        step;  // ciclo 5:                      |   beq $t0, $t1, 1 (no tomado)
        check(dut_conn.pc_out, 32'h18, "[conexiones] beq no tomado: PC = 0x18");

        step;  // ciclo 6:                      |   j 0x20
        check(dut_conn.pc_out, 32'h20, "[conexiones] j: PC = 0x20 (salta 0x1C)");

        step;  // ciclo 7:                      |   ori $t5, $zero, 0x8001
        check(dut_conn.u_regfile.regs[T5], 32'h00008001, "[conexiones] ori -> $t5 = 0x00008001 (ceros)");
        check(dut_conn.pc_out, 32'h24, "[conexiones] PC = 0x24");

        step;  // ciclos 8 y 9: beq $zero, $zero, -1 se queda en 0x24
        step;
        check(dut_conn.pc_out, 32'h24, "[conexiones] beq -1: el PC se queda en 0x24");
        check(dut_conn.u_regfile.regs[T4], 32'd0, "[conexiones] $t4 = 0: las dos addi saltadas no corrieron");
        check(dut_conn.u_regfile.regs[0], 32'd0, "[conexiones] $zero = 0");

        $display("-----------------------------------------");
        if (errors == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", checks, checks);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", errors, checks);
        $finish;
    end

    initial begin
        #2000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
