// tb_base.v
// Testbench base reutilizable para las pruebas por instruccion (issue #13).
//
// QUE HACE
//   - Instancia mips_top y le pasa los archivos de estado inicial de la prueba.
//   - Genera el reloj y aplica el reset sincrono.
//   - Despues del reset vuelve a cargar registros, memoria de datos y memoria de
//     instrucciones desde los archivos en mem/. Asi cada prueba arranca siempre
//     del mismo estado, aunque la instruccion 0 haya escrito algo durante el
//     ciclo de reset.
//   - Ofrece tareas que imprimen PASS o FAIL:
//       check_pc(esperado)           PC actual
//       check_reg(n, esperado)       registro n (0..31)
//       check_mem(dir, esperado)     palabra en la direccion de byte dir (alineada a 4)
//       check_ctrl(esperado)         las 12 senales de control de la instruccion en curso
//       check_ctrl_of("lw")          lo mismo, con los valores de la tabla del contrato
//       check_value(etq, obt, esp)   cualquier otro valor de 32 bits
//   - Vuelca las formas de onda en <TEST_NAME>.vcd (los scripts lo mueven a build/).
//   - Al final imprime el resumen con el formato que reconocen los scripts.
//
// MODELO DE TIEMPO (monociclo)
//   Tras start, PC = 0 y la instruccion 0 esta "en curso": sus senales de
//   control ya son visibles (check_ctrl). step(1) deja pasar un flanco de
//   subida: la instruccion se ejecuta y el PC avanza. Todas las revisiones
//   se hacen a mitad de ciclo (flanco de bajada), con las senales estables.
//
// COMO SE USA (ejemplo completo en tb/tb_ejemplo_base.v)
//
//   module tb_add;
//       tb_base #(
//           .TEST_NAME ("tb_add"),                     // = nombre del archivo
//           .IMEM_FILE ("mem/tests/add.hex"),
//           .REGS_FILE ("mem/tests/add_regs.hex"),
//           .DMEM_FILE ("mem/dmem_init.hex")
//       ) tb ();
//
//       initial begin
//           tb.start;                       // reset y estado inicial
//           tb.section("add $t2, $t0, $t1");
//           tb.check_ctrl_of("add");        // controles de la instruccion en curso
//           tb.step(1);                     // ejecuta 1 instruccion
//           tb.check_reg(10, 32'd8);        // $t2 = 8
//           tb.check_pc(32'h4);
//           tb.finish;                      // resumen PASS/FAIL
//       end
//   endmodule
//
// Para registrar una prueba nueva en los scripts, usar las fuentes del top
// (TOP_SRCS en scripts/run_all.sh y $TopSrcs en scripts/run_all.ps1).
//
// FORMATO DE LOS ARCHIVOS .hex
//   Una palabra de 32 bits por linea (8 digitos hex, sin 0x); se permiten
//   comentarios con //. Linea N = registro N, o palabra N (direccion 4*N).
//   La linea 0 del archivo de registros se ignora ($zero siempre vale 0).

`timescale 1ns/1ps

// ----------------------------------------------------------------------------
// Rutas dentro de mips_top (docs/Interfaces.md, secciones 4.12 y 8).
// Si cambia un nombre de instancia o de arreglo, solo se ajusta aqui.
// ----------------------------------------------------------------------------
`define TB_PC     dut.pc_out
`define TB_INSTR  dut.instruction
`define TB_REGS   dut.u_regfile.regs
`define TB_DMEM   dut.u_dmem.mem
`define TB_IMEM   dut.u_imem.mem
`define TB_CTRL   {dut.RegDst, dut.ALUSrc, dut.MemtoReg, dut.RegWrite, dut.MemRead, \
                   dut.MemWrite, dut.Branch, dut.Jump, dut.ExtOp, dut.ALUOp}

module tb_base #(
    parameter TEST_NAME      = "tb_base",            // nombre del .vcd (= archivo del testbench)
    parameter IMEM_FILE      = "mem/program.hex",
    parameter REGS_FILE      = "mem/regs_init.hex",
    parameter DMEM_FILE      = "mem/dmem_init.hex",
    parameter IMEM_ADDR_BITS = 8,                    // igual que en instruction_memory
    parameter DMEM_ADDR_BITS = 8,                    // igual que en data_memory
    parameter CLK_PERIOD     = 10,                   // ns
    parameter MAX_CYCLES     = 1000                  // limite antes de TIMEOUT
) ();

    reg clk;
    reg reset;

    integer pass_count;
    integer fail_count;
    integer cycle;          // instrucciones ejecutadas desde start
    integer i;

    // ------------------------------------------------------------------
    // Procesador bajo prueba
    // ------------------------------------------------------------------
    mips_top #(
        .IMEM_FILE (IMEM_FILE),
        .DMEM_FILE (DMEM_FILE),
        .REGS_FILE (REGS_FILE)
    ) dut (
        .clk   (clk),
        .reset (reset)
    );

    // ------------------------------------------------------------------
    // Reloj y valores iniciales
    // ------------------------------------------------------------------
    initial begin
        clk        = 1'b0;
        reset      = 1'b1;
        pass_count = 0;
        fail_count = 0;
        cycle      = 0;
    end

    always #(CLK_PERIOD / 2) clk = ~clk;

    // Evita que una prueba se cuelgue (por ejemplo, un salto mal calculado)
    initial begin
        #(CLK_PERIOD * (MAX_CYCLES + 5));
        $display("TIMEOUT: %0s supero %0d ciclos", TEST_NAME, MAX_CYCLES);
        $finish;
    end

    // ------------------------------------------------------------------
    // Utilidades internas
    // ------------------------------------------------------------------
    function [8*5:1] reg_name;
        input [4:0] n;
        begin
            case (n)
                5'd0:  reg_name = "$zero";  5'd1:  reg_name = "$at";
                5'd2:  reg_name = "$v0";    5'd3:  reg_name = "$v1";
                5'd4:  reg_name = "$a0";    5'd5:  reg_name = "$a1";
                5'd6:  reg_name = "$a2";    5'd7:  reg_name = "$a3";
                5'd8:  reg_name = "$t0";    5'd9:  reg_name = "$t1";
                5'd10: reg_name = "$t2";    5'd11: reg_name = "$t3";
                5'd12: reg_name = "$t4";    5'd13: reg_name = "$t5";
                5'd14: reg_name = "$t6";    5'd15: reg_name = "$t7";
                5'd16: reg_name = "$s0";    5'd17: reg_name = "$s1";
                5'd18: reg_name = "$s2";    5'd19: reg_name = "$s3";
                5'd20: reg_name = "$s4";    5'd21: reg_name = "$s5";
                5'd22: reg_name = "$s6";    5'd23: reg_name = "$s7";
                5'd24: reg_name = "$t8";    5'd25: reg_name = "$t9";
                5'd26: reg_name = "$k0";    5'd27: reg_name = "$k1";
                5'd28: reg_name = "$gp";    5'd29: reg_name = "$sp";
                5'd30: reg_name = "$fp";    default: reg_name = "$ra";
            endcase
        end
    endfunction

    task pass;
        begin
            pass_count = pass_count + 1;
        end
    endtask

    task fail;
        begin
            fail_count = fail_count + 1;
        end
    endtask

    task show_ctrl;
        input [11:0] v;
        begin
            $display("        RegDst=%b ALUSrc=%b MemtoReg=%b RegWrite=%b MemRead=%b MemWrite=%b Branch=%b Jump=%b ExtOp=%b ALUOp=%b",
                     v[11], v[10], v[9], v[8], v[7], v[6], v[5], v[4], v[3], v[2:0]);
        end
    endtask

    // Pone en 0 registros y memorias y vuelve a leer los archivos de la prueba
    task load_state;
        begin
            for (i = 0; i < 32; i = i + 1)
                `TB_REGS[i] = 32'h0000_0000;
            for (i = 0; i < (1 << DMEM_ADDR_BITS); i = i + 1)
                `TB_DMEM[i] = 32'h0000_0000;
            for (i = 0; i < (1 << IMEM_ADDR_BITS); i = i + 1)
                `TB_IMEM[i] = 32'h0000_0000;
            if (REGS_FILE != "") $readmemh(REGS_FILE, `TB_REGS);
            if (DMEM_FILE != "") $readmemh(DMEM_FILE, `TB_DMEM);
            if (IMEM_FILE != "") $readmemh(IMEM_FILE, `TB_IMEM);
            `TB_REGS[0] = 32'h0000_0000;    // como register_file: $zero vale 0 aunque el archivo diga otra cosa
        end
    endtask

    // ------------------------------------------------------------------
    // Control de la simulacion
    // ------------------------------------------------------------------

    // Abre el .vcd, aplica el reset y carga el estado inicial.
    // Al terminar: PC = 0, instruccion 0 en curso, a mitad de ciclo.
    task start;
        begin
            $dumpfile({TEST_NAME, ".vcd"});
            $dumpvars(0);
            $display("=== %0s ===", TEST_NAME);
            if (IMEM_FILE != "") $display("Programa:  %0s", IMEM_FILE); else $display("Programa:  (sin archivo)");
            if (REGS_FILE != "") $display("Registros: %0s", REGS_FILE); else $display("Registros: (sin archivo, todo en 0)");
            if (DMEM_FILE != "") $display("Memoria:   %0s", DMEM_FILE); else $display("Memoria:   (sin archivo, todo en 0)");

            reset = 1'b1;
            @(posedge clk);         // reset sincrono: PC <= 0
            @(negedge clk);
            reset = 1'b0;
            load_state;             // deshace lo que la instruccion 0 haya escrito en el reset
            cycle = 0;
            #1;
        end
    endtask

    // Ejecuta n instrucciones (n flancos de subida) y se detiene a mitad de ciclo
    task step;
        input integer n;
        integer k;
        begin
            for (k = 0; k < n; k = k + 1) begin
                @(posedge clk);
                cycle = cycle + 1;
            end
            @(negedge clk);
            #1;
        end
    endtask

    // Ejecuta hasta que el PC valga target (o falla tras max_steps instrucciones)
    task step_until_pc;
        input [31:0]  target;
        input integer max_steps;
        integer k;
        begin
            k = 0;
            while (`TB_PC !== target && k < max_steps) begin
                step(1);
                k = k + 1;
            end
            if (`TB_PC === target) begin
                $display("PASS  [ciclo %0d] el PC llego a 0x%08h en %0d instrucciones", cycle, target, k);
                pass;
            end else begin
                $display("FAIL  [ciclo %0d] el PC no llego a 0x%08h en %0d instrucciones (PC = 0x%08h)",
                         cycle, target, max_steps, `TB_PC);
                fail;
            end
        end
    endtask

    // Titulo para separar los casos en la salida
    task section;
        input [8*60:1] label;
        begin
            $display("--- %0s ---", label);
        end
    endtask

    // Muestra PC, instruccion y registros distintos de 0 (para depurar)
    task show_state;
        begin
            $display("        [ciclo %0d] PC = 0x%08h  instruccion = 0x%08h", cycle, `TB_PC, `TB_INSTR);
            for (i = 1; i < 32; i = i + 1)
                if (`TB_REGS[i] !== 32'h0000_0000)
                    $display("        %0s (r%0d) = 0x%08h (%0d)", reg_name(i), i, `TB_REGS[i], $signed(`TB_REGS[i]));
        end
    endtask

    // Imprime el resumen y termina la simulacion
    task finish;
        begin
            $display("-----------------------------------------");
            if (fail_count == 0)
                $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", pass_count, pass_count);
            else
                $display("RESULTADO: %0d FALLO(S) de %0d pruebas", fail_count, pass_count + fail_count);
            $finish;
        end
    endtask

    // ------------------------------------------------------------------
    // Verificaciones
    // ------------------------------------------------------------------
    task check_pc;
        input [31:0] expected;
        begin
            if (`TB_PC === expected) begin
                $display("PASS  [ciclo %0d] PC = 0x%08h", cycle, `TB_PC);
                pass;
            end else begin
                $display("FAIL  [ciclo %0d] PC = 0x%08h, se esperaba 0x%08h", cycle, `TB_PC, expected);
                fail;
            end
        end
    endtask

    task check_reg;
        input [4:0]  n;
        input [31:0] expected;
        begin
            if (`TB_REGS[n] === expected) begin
                $display("PASS  [ciclo %0d] %0s (r%0d) = 0x%08h (%0d)",
                         cycle, reg_name(n), n, `TB_REGS[n], $signed(`TB_REGS[n]));
                pass;
            end else begin
                $display("FAIL  [ciclo %0d] %0s (r%0d) = 0x%08h (%0d), se esperaba 0x%08h (%0d)",
                         cycle, reg_name(n), n, `TB_REGS[n], $signed(`TB_REGS[n]),
                         expected, $signed(expected));
                fail;
            end
        end
    endtask

    task check_mem;
        input [31:0] addr;          // direccion de byte, alineada a 4
        input [31:0] expected;
        reg   [31:0] got;
        begin
            got = `TB_DMEM[addr[DMEM_ADDR_BITS+1:2]];
            if (addr[1:0] !== 2'b00) begin
                $display("FAIL  [ciclo %0d] Mem[0x%08h]: direccion no alineada a 4", cycle, addr);
                fail;
            end else if (got === expected) begin
                $display("PASS  [ciclo %0d] Mem[0x%08h] = 0x%08h (%0d)", cycle, addr, got, $signed(got));
                pass;
            end else begin
                $display("FAIL  [ciclo %0d] Mem[0x%08h] = 0x%08h (%0d), se esperaba 0x%08h (%0d)",
                         cycle, addr, got, $signed(got), expected, $signed(expected));
                fail;
            end
        end
    endtask

    // Orden: RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch Jump ExtOp ALUOp[2:0]
    task check_ctrl;
        input [11:0] expected;
        reg   [11:0] got;
        begin
            got = `TB_CTRL;
            if (got === expected) begin
                $display("PASS  [ciclo %0d] controles de 0x%08h", cycle, `TB_INSTR);
                pass;
            end else begin
                $display("FAIL  [ciclo %0d] controles de 0x%08h", cycle, `TB_INSTR);
                $display("      obtenido:"); show_ctrl(got);
                $display("      esperado:"); show_ctrl(expected);
                fail;
            end
        end
    endtask

    // Controles esperados segun la tabla de la seccion 7 del contrato (x = 0)
    task check_ctrl_of;
        input [8*4:1] instr;
        begin
            case (instr)
                "add", "sub", "and", "or", "slt":
                         check_ctrl(12'b1_0_0_1_0_0_0_0_0_010);
                "addi":  check_ctrl(12'b0_1_0_1_0_0_0_0_0_000);
                "slti":  check_ctrl(12'b0_1_0_1_0_0_0_0_0_101);
                "andi":  check_ctrl(12'b0_1_0_1_0_0_0_0_1_011);
                "ori":   check_ctrl(12'b0_1_0_1_0_0_0_0_1_100);
                "lw":    check_ctrl(12'b0_1_1_1_1_0_0_0_0_000);
                "sw":    check_ctrl(12'b0_1_0_0_0_1_0_0_0_000);
                "beq":   check_ctrl(12'b0_0_0_0_0_0_1_0_0_001);
                "j":     check_ctrl(12'b0_0_0_0_0_0_0_1_0_000);
                default: begin
                    $display("FAIL  check_ctrl_of: instruccion desconocida \"%0s\"", instr);
                    fail;
                end
            endcase
        end
    endtask

    // Para cualquier otra senal: tb.check_value("alu_result", tb.dut.alu_result, 32'd8)
    task check_value;
        input [8*40:1] label;
        input [31:0]   got;
        input [31:0]   expected;
        begin
            if (got === expected) begin
                $display("PASS  [ciclo %0d] %0s = 0x%08h (%0d)", cycle, label, got, $signed(got));
                pass;
            end else begin
                $display("FAIL  [ciclo %0d] %0s = 0x%08h (%0d), se esperaba 0x%08h (%0d)",
                         cycle, label, got, $signed(got), expected, $signed(expected));
                fail;
            end
        end
    endtask

endmodule
