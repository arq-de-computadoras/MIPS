// tb_alu.v
// Testbench autoverificable de la ALU (issue #4). Módulo combinacional: no usa reloj.
// Casos por operación, la bandera Zero, desbordamiento en add/sub y slt con signo
// (incluidos los casos donde A - B se desborda). Los valores esperados están
// calculados a mano en los comentarios.

`timescale 1ns/1ps

module tb_alu;

    reg  [31:0] alu_a;
    reg  [31:0] alu_b;
    reg  [2:0]  ALUCtrl;
    wire [31:0] alu_result;
    wire        Zero;

    integer errors;
    integer checks;

    localparam ALU_AND = 3'b000;
    localparam ALU_OR  = 3'b001;
    localparam ALU_ADD = 3'b010;
    localparam ALU_SUB = 3'b110;
    localparam ALU_SLT = 3'b111;

    alu dut (
        .alu_a     (alu_a),
        .alu_b     (alu_b),
        .ALUCtrl   (ALUCtrl),
        .alu_result(alu_result),
        .Zero      (Zero)
    );

    task run;
        input [2:0]      op;
        input [31:0]     a;
        input [31:0]     b;
        input [31:0]     exp_result;
        input            exp_zero;
        input [8*44-1:0] label;
        begin
            ALUCtrl = op;
            alu_a   = a;
            alu_b   = b;
            #1;
            checks = checks + 1;
            if (alu_result === exp_result && Zero === exp_zero)
                $display("PASS  %0s | A=%h B=%h -> %h Zero=%b", label, a, b, alu_result, Zero);
            else begin
                $display("FAIL  %0s | A=%h B=%h -> %h Zero=%b (esp %h Zero=%b)",
                         label, a, b, alu_result, Zero, exp_result, exp_zero);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_alu.vcd");
        $dumpvars(0, tb_alu);

        errors = 0;
        checks = 0;

        // ---------------- and ----------------
        run(ALU_AND, 32'h0000000C, 32'h0000000A, 32'h00000008, 1'b0, "and 1100 & 1010 = 1000");
        run(ALU_AND, 32'h0F0F00FF, 32'h00FF0F0F, 32'h000F000F, 1'b0, "and con patrones");
        run(ALU_AND, 32'hF0F0F0F0, 32'h0F0F0F0F, 32'h00000000, 1'b1, "and sin bits comunes -> Zero");

        // ---------------- or ----------------
        run(ALU_OR,  32'h0000000C, 32'h0000000A, 32'h0000000E, 1'b0, "or 1100 | 1010 = 1110");
        run(ALU_OR,  32'h0F0F00FF, 32'h00FF0F0F, 32'h0FFF0FFF, 1'b0, "or con patrones");
        run(ALU_OR,  32'h00000000, 32'h00000000, 32'h00000000, 1'b1, "or 0 | 0 -> Zero");

        // ---------------- add ----------------
        run(ALU_ADD, 32'd5,        32'd3,        32'd8,        1'b0, "add 5 + 3 = 8");
        run(ALU_ADD, 32'hFFFFFFFB, 32'd3,        32'hFFFFFFFE, 1'b0, "add -5 + 3 = -2");
        run(ALU_ADD, 32'd20,       32'hFFFFFFFC, 32'd16,       1'b0, "add 20 + (-4) = 16 (lw con offset -4)");
        run(ALU_ADD, 32'hFFFFFFFF, 32'd1,        32'h00000000, 1'b1, "add -1 + 1 = 0 -> Zero");
        run(ALU_ADD, 32'h7FFFFFFF, 32'd1,        32'h80000000, 1'b0, "add desborda: se trunca, sin excepcion");

        // ---------------- sub ----------------
        run(ALU_SUB, 32'd10,       32'd3,        32'd7,        1'b0, "sub 10 - 3 = 7");
        run(ALU_SUB, 32'd3,        32'd10,       32'hFFFFFFF9, 1'b0, "sub 3 - 10 = -7");
        run(ALU_SUB, 32'd5,        32'd5,        32'h00000000, 1'b1, "sub 5 - 5 = 0 -> Zero (beq tomado)");
        run(ALU_SUB, 32'd5,        32'd3,        32'd2,        1'b0, "sub 5 - 3 -> Zero=0 (beq no tomado)");
        run(ALU_SUB, 32'h80000000, 32'd1,        32'h7FFFFFFF, 1'b0, "sub desborda: se trunca, sin excepcion");

        // ---------------- slt (con signo) ----------------
        run(ALU_SLT, 32'd3,        32'd5,        32'd1,        1'b0, "slt 3 < 5 -> 1");
        run(ALU_SLT, 32'd5,        32'd3,        32'd0,        1'b1, "slt 5 < 3 -> 0");
        run(ALU_SLT, 32'd5,        32'd5,        32'd0,        1'b1, "slt 5 < 5 -> 0 (igual no cuenta)");
        run(ALU_SLT, 32'hFFFFFFFD, 32'd2,        32'd1,        1'b0, "slt -3 < 2 -> 1 (con signo)");
        run(ALU_SLT, 32'd2,        32'hFFFFFFFD, 32'd0,        1'b1, "slt 2 < -3 -> 0 (con signo)");
        run(ALU_SLT, 32'hFFFFFFFB, 32'hFFFFFFFF, 32'd1,        1'b0, "slt -5 < -1 -> 1");
        // A - B se desborda: el bit de signo de la resta sale al reves y se corrige
        run(ALU_SLT, 32'h7FFFFFFF, 32'hFFFFFFFF, 32'd0,        1'b1, "slt max < -1 -> 0 (resta desborda)");
        run(ALU_SLT, 32'h80000000, 32'd1,        32'd1,        1'b0, "slt min < 1 -> 1 (resta desborda)");

        // ---------------- codigos no validos ----------------
        run(3'b011, 32'd5, 32'd3, 32'hxxxxxxxx, 1'bx, "ALUCtrl 011 no valido -> x");
        run(3'b100, 32'd5, 32'd3, 32'hxxxxxxxx, 1'bx, "ALUCtrl 100 no valido -> x");
        run(3'b101, 32'd5, 32'd3, 32'hxxxxxxxx, 1'bx, "ALUCtrl 101 no valido -> x");

        $display("-----------------------------------------");
        if (errors == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", checks, checks);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", errors, checks);
        $finish;
    end

    initial begin
        #1000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
