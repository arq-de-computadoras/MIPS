// tb_sign_ext.v
// Testbench autoverificable del extensor de inmediato (issue #7). Combinacional.
// 1. Casos a mano: positivo, negativo, límites 0x7FFF / 0x8000 y el 0x8F0F que
//    usan las pruebas de andi y ori.
// 2. Los 65 536 inmediatos posibles en los dos modos, comparados contra una
//    referencia calculada de otra forma ($signed para el signo).

`timescale 1ns/1ps

module tb_sign_ext;

    reg  [15:0] imm16;
    reg         ExtOp;
    wire [31:0] imm32;

    integer errors;
    integer checks;
    integer v;
    integer bad;
    reg  [31:0] ref_sign;
    reg  [31:0] ref_zero;

    sign_ext dut (
        .imm16(imm16),
        .ExtOp(ExtOp),
        .imm32(imm32)
    );

    task run;
        input [15:0]     imm;
        input            op;
        input [31:0]     expected;
        input [8*44-1:0] label;
        begin
            imm16 = imm;
            ExtOp = op;
            #1;
            checks = checks + 1;
            if (imm32 === expected)
                $display("PASS  %0s | %h -> %h", label, imm, imm32);
            else begin
                $display("FAIL  %0s | %h -> %h (esp %h)", label, imm, imm32, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_sign_ext.vcd");
        $dumpvars(0, tb_sign_ext);

        errors = 0;
        checks = 0;

        // ---------------- con signo (ExtOp = 0) ----------------
        run(16'h0005, 1'b0, 32'h00000005, "signo: 5 -> 5");
        run(16'hFFFB, 1'b0, 32'hFFFFFFFB, "signo: -5 sigue siendo -5 (addi)");
        run(16'h7FFF, 1'b0, 32'h00007FFF, "signo: 0x7FFF (mayor positivo)");
        run(16'h8000, 1'b0, 32'hFFFF8000, "signo: 0x8000 (mas negativo, -32768)");
        run(16'hFFFC, 1'b0, 32'hFFFFFFFC, "signo: -4 (offset de lw/sw o beq)");

        // ---------------- con ceros (ExtOp = 1) ----------------
        run(16'h0005, 1'b1, 32'h00000005, "ceros: 5 -> 5 (igual que con signo)");
        run(16'hFFFB, 1'b1, 32'h0000FFFB, "ceros: 0xFFFB -> 0x0000FFFB");
        run(16'h8F0F, 1'b1, 32'h00008F0F, "ceros: 0x8F0F (prueba de andi)");
        run(16'h8000, 1'b1, 32'h00008000, "ceros: 0x8000 (prueba de ori)");

        // ---------------- los 65 536 inmediatos en los dos modos ----------------
        bad = 0;
        for (v = 0; v < 65536; v = v + 1) begin
            imm16 = v[15:0];
            ref_sign = $signed(v[15:0]);    // extensión con signo hecha por Verilog
            ref_zero = v[15:0];             // extensión con ceros
            ExtOp = 1'b0; #1;
            if (imm32 !== ref_sign) bad = bad + 1;
            ExtOp = 1'b1; #1;
            if (imm32 !== ref_zero) bad = bad + 1;
        end
        checks = checks + 1;
        if (bad == 0)
            $display("PASS  los 65536 inmediatos en los dos modos | 131072 comparaciones");
        else begin
            $display("FAIL  barrido completo: %0d comparaciones incorrectas", bad);
            errors = errors + 1;
        end

        $display("-----------------------------------------");
        if (errors == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", checks, checks);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", errors, checks);
        $finish;
    end

    initial begin
        #300000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
