// tb_exec_path.v
// Prueba en conjunto de la ruta de ejecución y escritura (issues #6 y #7):
// todos los módulos del datapath menos la búsqueda (PC, memoria de instrucciones
// y siguiente PC). El testbench pone la instrucción y cada flanco la ejecuta:
//
//   instrucción -> control_unit -> señales de control
//   rs, rt -> register_file -> read_data1, read_data2
//   imm16 -> sign_ext (ExtOp) -> imm32
//   Mux1 (RegDst):   rt o rd          -> write_reg
//   Mux2 (ALUSrc):   read_data2 o imm32 -> alu_b
//   alu_control + alu -> alu_result, Zero
//   data_memory (MemRead, MemWrite) en la dirección alu_result
//   Mux3 (MemtoReg): alu_result o mem_read_data -> write_data -> register_file
//
// Usa los nombres de señales de la sección 8 de docs/Interfaces.md.
// Estado inicial: mem/tests/exec_regs.hex ($t0 = 5, $t1 = 3) y
// mem/tests/dmem_tb.hex (Mem[0x000] = 500, Mem[0x004] = 780, Mem[0x008] = 609).

`timescale 1ns/1ps

module tb_exec_path;

    reg         clk;
    reg  [31:0] instruction;

    // Campos de la instrucción
    wire [5:0]  opcode = instruction[31:26];
    wire [4:0]  rs     = instruction[25:21];
    wire [4:0]  rt     = instruction[20:16];
    wire [4:0]  rd     = instruction[15:11];
    wire [5:0]  funct  = instruction[5:0];
    wire [15:0] imm16  = instruction[15:0];

    // Señales de control
    wire        RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite;
    wire        Branch, Jump, ExtOp;
    wire [2:0]  ALUOp, ALUCtrl;

    // Datos
    wire [4:0]  write_reg;
    wire [31:0] read_data1, read_data2, imm32, alu_b, alu_result, mem_read_data, write_data;
    wire        Zero;

    integer errors;
    integer checks;

    localparam [4:0] ZERO = 5'd0, T0 = 5'd8, T1 = 5'd9, T2 = 5'd10, T3 = 5'd11,
                     T4 = 5'd12, T5 = 5'd13, T6 = 5'd14, T7 = 5'd15;

    // ---------------- Módulos (todos reales) ----------------
    control_unit u_control (
        .opcode(opcode), .RegDst(RegDst), .ALUSrc(ALUSrc), .MemtoReg(MemtoReg),
        .RegWrite(RegWrite), .MemRead(MemRead), .MemWrite(MemWrite),
        .Branch(Branch), .Jump(Jump), .ExtOp(ExtOp), .ALUOp(ALUOp)
    );

    mux2 #(.WIDTH(5)) u_mux1 (.in0(rt), .in1(rd), .sel(RegDst), .out(write_reg));

    register_file #(.REGS_FILE("mem/tests/exec_regs.hex")) u_regfile (
        .clk(clk), .RegWrite(RegWrite), .read_reg1(rs), .read_reg2(rt),
        .write_reg(write_reg), .write_data(write_data),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    sign_ext u_sign_ext (.imm16(imm16), .ExtOp(ExtOp), .imm32(imm32));

    mux2 #(.WIDTH(32)) u_mux2 (.in0(read_data2), .in1(imm32), .sel(ALUSrc), .out(alu_b));

    alu_control u_alu_control (.ALUOp(ALUOp), .funct(funct), .ALUCtrl(ALUCtrl));

    alu u_alu (.alu_a(read_data1), .alu_b(alu_b), .ALUCtrl(ALUCtrl),
               .alu_result(alu_result), .Zero(Zero));

    data_memory #(.ADDR_BITS(8), .MEM_FILE("mem/tests/dmem_tb.hex")) u_dmem (
        .clk(clk), .MemRead(MemRead), .MemWrite(MemWrite), .addr(alu_result),
        .write_data(read_data2), .read_data(mem_read_data)
    );

    mux2 #(.WIDTH(32)) u_mux3 (.in0(alu_result), .in1(mem_read_data), .sel(MemtoReg), .out(write_data));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // ---------------- Codificación ----------------
    function [31:0] r_type;
        input [4:0] s, t, d;
        input [5:0] fn;
        r_type = {6'b000000, s, t, d, 5'b00000, fn};
    endfunction

    function [31:0] i_type;
        input [5:0]  op;
        input [4:0]  s, t;
        input [15:0] imm;
        i_type = {op, s, t, imm};
    endfunction

    // Ejecuta una instrucción durante un ciclo completo
    task exec;
        input [31:0]     instr;
        input [8*28-1:0] asm;
        begin
            @(negedge clk);
            instruction = instr;
            #1 $display("----  %-26s %h | write_reg=%0d alu_result=%h write_data=%h RegWrite=%b MemWrite=%b",
                        asm, instr, write_reg, alu_result, write_data, RegWrite, MemWrite);
            @(posedge clk); #1;
        end
    endtask

    task check;
        input [31:0]     got;
        input [31:0]     expected;
        input [8*40-1:0] label;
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

    initial begin
        $dumpfile("tb_exec_path.vcd");
        $dumpvars(0, tb_exec_path);

        errors = 0;
        checks = 0;
        instruction = 32'h00000000;

        // Tipo R: RegDst = 1, el resultado va a rd
        exec(r_type(T0, T1, T2, 6'b100000), "add  $t2, $t0, $t1");
        check(u_regfile.regs[T2], 32'd8, "$t2 = 5 + 3 (se escribe en rd)");

        // Tipo I: RegDst = 0, el resultado va a rt; inmediato con signo
        exec(i_type(6'b001000, T0, T3, 16'hFFFB), "addi $t3, $t0, -5");
        check(u_regfile.regs[T3], 32'd0, "$t3 = 5 + (-5) = 0 (se escribe en rt)");

        // ori: extensión con ceros
        exec(i_type(6'b001101, ZERO, T4, 16'h8000), "ori  $t4, $zero, 0x8000");
        check(u_regfile.regs[T4], 32'h00008000, "$t4 = 0x00008000 (con ceros)");

        // sw: la ALU calcula la dirección, Mem[dir] = rt, no escribe registro
        exec(i_type(6'b101011, ZERO, T2, 16'h0004), "sw   $t2, 4($zero)");
        check(u_dmem.mem[1], 32'd8, "Mem[0x004]: 780 -> 8");
        check(u_regfile.regs[T2], 32'd8, "sw no cambia $t2");

        // lw: Mux3 deja pasar el dato de memoria
        exec(i_type(6'b100011, ZERO, T5, 16'h0008), "lw   $t5, 8($zero)");
        check(u_regfile.regs[T5], 32'd609, "$t5 = Mem[0x008] = 609 (MemtoReg = 1)");

        // lw de lo que acaba de escribir el sw
        exec(i_type(6'b100011, ZERO, T6, 16'h0004), "lw   $t6, 4($zero)");
        check(u_regfile.regs[T6], 32'd8, "$t6 = Mem[0x004] = 8 (lo del sw)");

        // slt con signo
        exec(r_type(T1, T0, T6, 6'b101010), "slt  $t6, $t1, $t0");
        check(u_regfile.regs[T6], 32'd1, "$t6 = (3 < 5) = 1");

        // sub con resultado negativo
        exec(r_type(T1, T0, T7, 6'b100010), "sub  $t7, $t1, $t0");
        check(u_regfile.regs[T7], 32'hFFFFFFFE, "$t7 = 3 - 5 = -2");

        // Escritura en $zero: se descarta
        exec(r_type(T0, T1, ZERO, 6'b100000), "add  $zero, $t0, $t1");
        check(u_regfile.regs[0], 32'd0, "$zero sigue en 0");

        // beq: la ALU resta y Zero = 1, pero no escribe registros ni memoria
        @(negedge clk);
        instruction = i_type(6'b000100, T0, T0, 16'h0004);
        #1 check({31'b0, Zero}, 32'd1, "beq $t0, $t0: Zero = 1 (iguales)");
        check({31'b0, RegWrite | MemWrite}, 32'd0, "beq no escribe registros ni memoria");
        @(posedge clk); #1;
        check(u_regfile.regs[T0], 32'd5, "$t0 sigue en 5 despues del beq");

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
