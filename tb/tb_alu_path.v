// tb_alu_path.v
// Prueba en conjunto de la ruta de la ALU (issues #4 y #5):
//   control_unit -> alu_control -> alu
//
// Para cada instrucción se arma su código máquina y se recorre el mismo camino
// que en el datapath:
//   opcode  -> control_unit -> ALUOp, ALUSrc, ExtOp
//   ALUOp + funct -> alu_control -> ALUCtrl
//   A = registro rs;  B = Mux2(ALUSrc): registro rt o inmediato extendido
//   alu(A, B, ALUCtrl) -> alu_result, Zero
//
// Todavía no hay banco de registros ni extensor, así que el testbench los modela:
//   registros fijos: $t0 = 5, $t1 = 3, $t2 = -3, $t3 = 0x0F0F00FF,
//                    $t4 = 0x00FF0F0F, $t5 = 5, $s0 = 0x100
//   extensión del inmediato con signo o con ceros según ExtOp.

`timescale 1ns/1ps

module tb_alu_path;

    reg  [31:0] instruction;

    wire        RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite;
    wire        Branch, Jump, ExtOp;
    wire [2:0]  ALUOp;
    wire [2:0]  ALUCtrl;
    wire [31:0] read_data1, read_data2, imm32, alu_b, alu_result;
    wire        Zero;

    integer errors;
    integer checks;

    // Números de registro
    localparam [4:0] T0 = 5'd8, T1 = 5'd9, T2 = 5'd10, T3 = 5'd11, T4 = 5'd12,
                     T5 = 5'd13, T6 = 5'd14, S0 = 5'd16;

    // ---------------- Módulos reales ----------------
    control_unit u_control (
        .opcode   (instruction[31:26]),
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

    alu_control u_alu_control (
        .ALUOp  (ALUOp),
        .funct  (instruction[5:0]),
        .ALUCtrl(ALUCtrl)
    );

    alu u_alu (
        .alu_a     (read_data1),
        .alu_b     (alu_b),
        .ALUCtrl   (ALUCtrl),
        .alu_result(alu_result),
        .Zero      (Zero)
    );

    // ---------------- Modelos provisionales ----------------
    function [31:0] reg_value;
        input [4:0] r;
        begin
            case (r)
                T0:      reg_value = 32'd5;
                T1:      reg_value = 32'd3;
                T2:      reg_value = 32'hFFFFFFFD;   // -3
                T3:      reg_value = 32'h0F0F00FF;
                T4:      reg_value = 32'h00FF0F0F;
                T5:      reg_value = 32'd5;
                S0:      reg_value = 32'h00000100;   // dirección base
                default: reg_value = 32'd0;
            endcase
        end
    endfunction

    assign read_data1 = reg_value(instruction[25:21]);                     // rs
    assign read_data2 = reg_value(instruction[20:16]);                     // rt
    assign imm32      = ExtOp ? {16'h0000, instruction[15:0]}              // sign_ext
                              : {{16{instruction[15]}}, instruction[15:0]};
    assign alu_b      = ALUSrc ? imm32 : read_data2;                       // Mux2

    // ---------------- Codificación ----------------
    function [31:0] r_type;
        input [4:0] rs, rt, rd;
        input [5:0] funct;
        r_type = {6'b000000, rs, rt, rd, 5'b00000, funct};
    endfunction

    function [31:0] i_type;
        input [5:0]  op;
        input [4:0]  rs, rt;
        input [15:0] imm;
        i_type = {op, rs, rt, imm};
    endfunction

    task run;
        input [31:0]     instr;
        input [2:0]      exp_ctrl;
        input [31:0]     exp_result;
        input            exp_zero;
        input [8*30-1:0] asm;
        begin
            instruction = instr;
            #1;
            checks = checks + 1;
            if (ALUCtrl === exp_ctrl && alu_result === exp_result && Zero === exp_zero)
                $display("PASS  %-26s %h | ALUOp=%b ALUCtrl=%b A=%h B=%h -> %h Zero=%b",
                         asm, instr, ALUOp, ALUCtrl, read_data1, alu_b, alu_result, Zero);
            else begin
                $display("FAIL  %-26s %h | ALUOp=%b ALUCtrl=%b A=%h B=%h -> %h Zero=%b",
                         asm, instr, ALUOp, ALUCtrl, read_data1, alu_b, alu_result, Zero);
                $display("      esperado: ALUCtrl=%b -> %h Zero=%b", exp_ctrl, exp_result, exp_zero);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_alu_path.vcd");
        $dumpvars(0, tb_alu_path);

        errors = 0;
        checks = 0;

        // ---------------- Tipo R ----------------
        run(r_type(T0, T1, T6, 6'b100000), 3'b010, 32'd8,        1'b0, "add  $t6, $t0, $t1");
        run(r_type(T0, T1, T6, 6'b100010), 3'b110, 32'd2,        1'b0, "sub  $t6, $t0, $t1");
        run(r_type(T3, T4, T6, 6'b100100), 3'b000, 32'h000F000F, 1'b0, "and  $t6, $t3, $t4");
        run(r_type(T3, T4, T6, 6'b100101), 3'b001, 32'h0FFF0FFF, 1'b0, "or   $t6, $t3, $t4");
        run(r_type(T2, T1, T6, 6'b101010), 3'b111, 32'd1,        1'b0, "slt  $t6, $t2, $t1");   // -3 < 3
        run(r_type(T0, T1, T6, 6'b101010), 3'b111, 32'd0,        1'b1, "slt  $t6, $t0, $t1");   //  5 < 3

        // ---------------- Tipo I aritméticas y lógicas ----------------
        run(i_type(6'b001000, T0, T6, 16'hFFFB), 3'b010, 32'd0,  1'b1, "addi $t6, $t0, -5");    // 5 + (-5)
        run(i_type(6'b001010, T2, T6, 16'hFFFF), 3'b111, 32'd1,  1'b0, "slti $t6, $t2, -1");    // -3 < -1
        run(i_type(6'b001010, T0, T6, 16'h0003), 3'b111, 32'd0,  1'b1, "slti $t6, $t0, 3");     //  5 < 3
        // andi y ori extienden con ceros: los 16 bits altos del inmediato valen 0
        run(i_type(6'b001100, T3, T6, 16'h8F0F), 3'b000, 32'h0000000F, 1'b0, "andi $t6, $t3, 0x8F0F");
        run(i_type(6'b001101, T1, T6, 16'h8000), 3'b001, 32'h00008003, 1'b0, "ori  $t6, $t1, 0x8000");

        // ---------------- Memoria: la ALU calcula la dirección ----------------
        run(i_type(6'b100011, S0, T6, 16'h0008), 3'b010, 32'h00000108, 1'b0, "lw   $t6, 8($s0)");
        run(i_type(6'b101011, S0, T1, 16'hFFFC), 3'b010, 32'h000000FC, 1'b0, "sw   $t1, -4($s0)");

        // ---------------- beq: la ALU resta y Zero decide ----------------
        run(i_type(6'b000100, T0, T5, 16'h0002), 3'b110, 32'd0,  1'b1, "beq  $t0, $t5 (5 = 5)");
        run(i_type(6'b000100, T0, T1, 16'h0002), 3'b110, 32'd2,  1'b0, "beq  $t0, $t1 (5 != 3)");

        // ---------------- j: el resultado de la ALU no se usa ----------------
        instruction = {6'b000010, 26'd16};
        #1;
        checks = checks + 1;
        if (Jump === 1'b1 && RegWrite === 1'b0 && MemWrite === 1'b0 && Branch === 1'b0)
            $display("PASS  %-26s %h | Jump=1, no escribe registro ni memoria: la ALU no afecta",
                     "j    0x40", instruction);
        else begin
            $display("FAIL  j: Jump=%b RegWrite=%b MemWrite=%b Branch=%b", Jump, RegWrite, MemWrite, Branch);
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
        #1000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
