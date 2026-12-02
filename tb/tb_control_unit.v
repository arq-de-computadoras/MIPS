`timescale 1ns/1ps
// ============================================================================
// tb_control_unit - Testbench de la unidad de control principal (issue #10)
//
// Correr con los scripts del repo:
//   ./scripts/run_all.sh control_unit        (Linux / macOS)
//   .\scripts\run_all.ps1 control_unit     (Windows)
//
// Prueba 1: los 9 opcodes soportados contra la tabla de la seccion 7 de
//           docs/interfaces.md (las x se esperan en 0).
// Prueba 2: los 64 opcodes posibles. Todo opcode no soportado debe dejar
//           todas las senales en 0 (en especial RegWrite, MemWrite, Branch
//           y Jump, para no alterar el estado).
// ============================================================================
module tb_control_unit;

    reg  [5:0] opcode;
    wire       RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite;
    wire       Branch, Jump, ExtOp;
    wire [2:0] ALUOp;

    // Salidas agrupadas en el orden de la tabla:
    // RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch Jump ExtOp ALUOp[2:0]
    wire [11:0] ctrl = {RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite,
                        Branch, Jump, ExtOp, ALUOp};

    integer pass_count;
    integer fail_count;
    integer op;

    control_unit dut (
        .opcode   (opcode),
        .RegDst   (RegDst),
        .ALUSrc   (ALUSrc),
        .MemtoReg (MemtoReg),
        .RegWrite (RegWrite),
        .MemRead  (MemRead),
        .MemWrite (MemWrite),
        .Branch   (Branch),
        .Jump     (Jump),
        .ExtOp    (ExtOp),
        .ALUOp    (ALUOp)
    );

    // ------------------------------------------------------------------
    // Valores esperados (tabla de la seccion 7, x = 0)
    //                         RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch Jump ExtOp ALUOp
    // ------------------------------------------------------------------
    localparam [11:0] EXP_RTYPE = 12'b1_0_0_1_0_0_0_0_0_010;
    localparam [11:0] EXP_ADDI  = 12'b0_1_0_1_0_0_0_0_0_000;
    localparam [11:0] EXP_SLTI  = 12'b0_1_0_1_0_0_0_0_0_101;
    localparam [11:0] EXP_ANDI  = 12'b0_1_0_1_0_0_0_0_1_011;
    localparam [11:0] EXP_ORI   = 12'b0_1_0_1_0_0_0_0_1_100;
    localparam [11:0] EXP_LW    = 12'b0_1_1_1_1_0_0_0_0_000;
    localparam [11:0] EXP_SW    = 12'b0_1_0_0_0_1_0_0_0_000;
    localparam [11:0] EXP_BEQ   = 12'b0_0_0_0_0_0_1_0_0_001;
    localparam [11:0] EXP_J     = 12'b0_0_0_0_0_0_0_1_0_000;

    task show;
        input [11:0] v;
        begin
            $display("        RegDst=%b ALUSrc=%b MemtoReg=%b RegWrite=%b MemRead=%b MemWrite=%b Branch=%b Jump=%b ExtOp=%b ALUOp=%b",
                     v[11], v[10], v[9], v[8], v[7], v[6], v[5], v[4], v[3], v[2:0]);
        end
    endtask

    task check_op;
        input [5:0]     op_in;
        input [11:0]    expected;
        input [8*8:1]   name;
        begin
            opcode = op_in;
            #1;
            if (ctrl === expected) begin
                $display("PASS  %0s (opcode %b)", name, op_in);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL  %0s (opcode %b)", name, op_in);
                $display("      obtenido:"); show(ctrl);
                $display("      esperado:"); show(expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    function is_supported;
        input [5:0] o;
        begin
            is_supported = (o == 6'b000000) || (o == 6'b001000) || (o == 6'b001010) ||
                           (o == 6'b001100) || (o == 6'b001101) || (o == 6'b100011) ||
                           (o == 6'b101011) || (o == 6'b000100) || (o == 6'b000010);
        end
    endfunction

    initial begin
        $dumpfile("tb_control_unit.vcd");
        $dumpvars(0, tb_control_unit);

        pass_count = 0; fail_count = 0;

        $display("--- 1. Los 9 opcodes soportados ---");
        check_op(6'b000000, EXP_RTYPE, "tipo R");
        check_op(6'b001000, EXP_ADDI,  "addi");
        check_op(6'b001010, EXP_SLTI,  "slti");
        check_op(6'b001100, EXP_ANDI,  "andi");
        check_op(6'b001101, EXP_ORI,   "ori");
        check_op(6'b100011, EXP_LW,    "lw");
        check_op(6'b101011, EXP_SW,    "sw");
        check_op(6'b000100, EXP_BEQ,   "beq");
        check_op(6'b000010, EXP_J,     "j");

        $display("--- 2. Opcodes no soportados (55 de 64) ---");
        for (op = 0; op < 64; op = op + 1) begin
            if (!is_supported(op[5:0])) begin
                opcode = op[5:0];
                #1;
                if (ctrl === 12'b0) begin
                    pass_count = pass_count + 1;
                end else begin
                    $display("FAIL  opcode %b no soportado deberia dar todo en 0", op[5:0]);
                    if (RegWrite || MemWrite || Branch || Jump)
                        $display("      ALTERA EL ESTADO: RegWrite=%b MemWrite=%b Branch=%b Jump=%b",
                                 RegWrite, MemWrite, Branch, Jump);
                    show(ctrl);
                    fail_count = fail_count + 1;
                end
            end
        end
        $display("Revisados los 55 opcodes no soportados.");

        $display("-----------------------------------------");
        if (fail_count == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", pass_count, pass_count);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", fail_count, pass_count + fail_count);
        $finish;
    end

    // Evita que la simulación se cuelgue si algo falla
    initial begin
        #10000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
