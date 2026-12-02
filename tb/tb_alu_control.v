// tb_alu_control.v
// Testbench autoverificable del control de la ALU (issue #5). Combinacional.
// 1. Los 5 funct de tipo R con ALUOp = 010.
// 2. Cada ALUOp de las instrucciones I con los 64 funct posibles: el resultado
//    no debe cambiar, porque en esas instrucciones funct no existe (son bits
//    del inmediato).
// 3. funct no soportados con ALUOp = 010 y ALUOp no usados -> xxx.

`timescale 1ns/1ps

module tb_alu_control;

    reg  [2:0] ALUOp;
    reg  [5:0] funct;
    wire [2:0] ALUCtrl;

    integer errors;
    integer checks;
    integer f;
    integer bad;

    alu_control dut (
        .ALUOp  (ALUOp),
        .funct  (funct),
        .ALUCtrl(ALUCtrl)
    );

    task check;
        input [2:0]      op;
        input [5:0]      fn;
        input [2:0]      expected;
        input [8*40-1:0] label;
        begin
            ALUOp = op;
            funct = fn;
            #1;
            checks = checks + 1;
            if (ALUCtrl === expected)
                $display("PASS  %0s | ALUOp=%b funct=%b -> ALUCtrl=%b", label, op, fn, ALUCtrl);
            else begin
                $display("FAIL  %0s | ALUOp=%b funct=%b -> ALUCtrl=%b (esp %b)", label, op, fn, ALUCtrl, expected);
                errors = errors + 1;
            end
        end
    endtask

    // Para un ALUOp de instrucción I, prueba los 64 funct: todos deben dar lo mismo
    task check_all_funct;
        input [2:0]      op;
        input [2:0]      expected;
        input [8*40-1:0] label;
        begin
            bad = 0;
            for (f = 0; f < 64; f = f + 1) begin
                ALUOp = op;
                funct = f[5:0];
                #1;
                if (ALUCtrl !== expected) begin
                    if (bad == 0)
                        $display("FAIL  %0s | funct=%b -> ALUCtrl=%b (esp %b)", label, f[5:0], ALUCtrl, expected);
                    bad = bad + 1;
                end
            end
            checks = checks + 1;
            if (bad == 0)
                $display("PASS  %0s | ALUOp=%b -> ALUCtrl=%b con los 64 funct", label, op, expected);
            else begin
                $display("FAIL  %0s | %0d de 64 funct dieron otro valor", label, bad);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_alu_control.vcd");
        $dumpvars(0, tb_alu_control);

        errors = 0;
        checks = 0;

        // 1. Tipo R: decide funct
        check(3'b010, 6'b100000, 3'b010, "add  (tipo R)");
        check(3'b010, 6'b100010, 3'b110, "sub  (tipo R)");
        check(3'b010, 6'b100100, 3'b000, "and  (tipo R)");
        check(3'b010, 6'b100101, 3'b001, "or   (tipo R)");
        check(3'b010, 6'b101010, 3'b111, "slt  (tipo R)");

        // 2. Instrucciones I: funct se ignora
        check_all_funct(3'b000, 3'b010, "lw, sw, addi -> add");
        check_all_funct(3'b001, 3'b110, "beq -> sub");
        check_all_funct(3'b011, 3'b000, "andi -> and");
        check_all_funct(3'b100, 3'b001, "ori -> or");
        check_all_funct(3'b101, 3'b111, "slti -> slt");

        // 3. Combinaciones no soportadas -> xxx
        check(3'b010, 6'b000000, 3'bxxx, "funct 000000 (sll/nop) no soportado");
        check(3'b010, 6'b100001, 3'bxxx, "funct 100001 (addu) no soportado");
        check(3'b010, 6'b101011, 3'bxxx, "funct 101011 (sltu) no soportado");
        check(3'b110, 6'b100000, 3'bxxx, "ALUOp 110 no usado");
        check(3'b111, 6'b100000, 3'bxxx, "ALUOp 111 no usado");

        $display("-----------------------------------------");
        if (errors == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", checks, checks);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", errors, checks);
        $finish;
    end

    initial begin
        #5000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
