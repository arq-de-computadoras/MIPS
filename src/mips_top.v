// mips_top.v
// Top-level del datapath monociclo MIPS de 32 bits (issue #12).
// Conecta todos los módulos con los nombres de señales de la sección 8 de
// docs/Interfaces.md. Cada instrucción se completa en un ciclo de reloj:
//
//   1. Búsqueda:   pc_out -> instruction_memory -> instruction
//   2. Decodif.:   opcode -> control_unit -> señales de control
//                  rs, rt -> register_file -> read_data1, read_data2
//                  imm16 -> sign_ext (ExtOp) -> imm32
//   3. Ejecución:  Mux2 (ALUSrc) -> alu_b;  ALUOp + funct -> alu_control -> ALUCtrl
//                  alu(read_data1, alu_b) -> alu_result, Zero
//   4. Memoria:    data_memory en la dirección alu_result (lw lee, sw escribe read_data2)
//   5. Escritura:  Mux3 (MemtoReg) -> write_data;  Mux1 (RegDst) -> write_reg
//                  register_file guarda write_data en el flanco de subida si RegWrite = 1
//   Siguiente PC:  next_pc_logic -> PC + 4, destino de beq (Branch & Zero) o de j (Jump)
//                  y el pc lo carga en el flanco de subida.
//
// Los nombres de instancia (u_pc, u_regfile, u_dmem, ...) están en la sección 4.12
// del contrato: los testbenches leen por jerarquía, por ejemplo dut.u_regfile.regs[8].

module mips_top #(
    parameter IMEM_FILE = "mem/program.hex",    // programa a ejecutar
    parameter DMEM_FILE = "mem/dmem_init.hex",  // estado inicial de la memoria de datos
    parameter REGS_FILE = "mem/regs_init.hex"   // estado inicial de los registros
) (
    input  wire clk,    // reloj
    input  wire reset   // reset síncrono, activo en alto (solo afecta al PC)
);

    // ------------------------------------------------------------------
    // Señales internas (docs/Interfaces.md, sección 8)
    // ------------------------------------------------------------------

    // Búsqueda y siguiente PC
    wire [31:0] pc_out;         // dirección de la instrucción actual
    wire [31:0] instruction;    // instrucción de 32 bits
    wire [31:0] pc_plus4;       // PC + 4
    wire [31:0] next_pc;        // siguiente PC ya seleccionado

    // Campos de la instrucción
    wire [5:0]  opcode      = instruction[31:26];
    wire [4:0]  rs          = instruction[25:21];
    wire [4:0]  rt          = instruction[20:16];
    wire [4:0]  rd          = instruction[15:11];
    wire [5:0]  funct       = instruction[5:0];
    wire [15:0] imm16       = instruction[15:0];
    wire [25:0] instr_index = instruction[25:0];

    // Señales de control
    wire        RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite;
    wire        Branch, Jump, ExtOp;
    wire [2:0]  ALUOp;
    wire [2:0]  ALUCtrl;

    // Datos
    wire [4:0]  write_reg;      // registro destino (salida de Mux1)
    wire [31:0] read_data1;     // registro rs
    wire [31:0] read_data2;     // registro rt
    wire [31:0] imm32;          // inmediato extendido
    wire [31:0] alu_b;          // segundo operando de la ALU (salida de Mux2)
    wire [31:0] alu_result;     // resultado de la ALU / dirección de memoria
    wire        Zero;           // 1 si alu_result == 0
    wire [31:0] mem_read_data;  // dato leído de la memoria de datos
    wire [31:0] write_data;     // dato que se escribe en el registro (salida de Mux3)

    // ------------------------------------------------------------------
    // 1. Búsqueda
    // ------------------------------------------------------------------
    pc u_pc (
        .clk    (clk),
        .reset  (reset),
        .next_pc(next_pc),
        .pc_out (pc_out)
    );

    instruction_memory #(
        .ADDR_BITS(8),
        .MEM_FILE (IMEM_FILE)
    ) u_imem (
        .addr       (pc_out),
        .instruction(instruction)
    );

    // ------------------------------------------------------------------
    // 2. Decodificación: control, registros y extensor
    // ------------------------------------------------------------------
    control_unit u_control (
        .opcode  (opcode),
        .RegDst  (RegDst),
        .ALUSrc  (ALUSrc),
        .MemtoReg(MemtoReg),
        .RegWrite(RegWrite),
        .MemRead (MemRead),
        .MemWrite(MemWrite),
        .Branch  (Branch),
        .Jump    (Jump),
        .ExtOp   (ExtOp),
        .ALUOp   (ALUOp)
    );

    // Mux1 (RegDst): rt en tipo I, rd en tipo R
    mux2 #(.WIDTH(5)) u_mux1 (
        .in0(rt),
        .in1(rd),
        .sel(RegDst),
        .out(write_reg)
    );

    register_file #(
        .REGS_FILE(REGS_FILE)
    ) u_regfile (
        .clk       (clk),
        .RegWrite  (RegWrite),
        .read_reg1 (rs),
        .read_reg2 (rt),
        .write_reg (write_reg),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    sign_ext u_sign_ext (
        .imm16(imm16),
        .ExtOp(ExtOp),
        .imm32(imm32)
    );

    // ------------------------------------------------------------------
    // 3. Ejecución
    // ------------------------------------------------------------------

    // Mux2 (ALUSrc): registro rt o inmediato extendido
    mux2 #(.WIDTH(32)) u_mux2 (
        .in0(read_data2),
        .in1(imm32),
        .sel(ALUSrc),
        .out(alu_b)
    );

    alu_control u_alu_control (
        .ALUOp  (ALUOp),
        .funct  (funct),
        .ALUCtrl(ALUCtrl)
    );

    alu u_alu (
        .alu_a     (read_data1),
        .alu_b     (alu_b),
        .ALUCtrl   (ALUCtrl),
        .alu_result(alu_result),
        .Zero      (Zero)
    );

    // ------------------------------------------------------------------
    // 4. Memoria de datos
    // ------------------------------------------------------------------
    data_memory #(
        .ADDR_BITS(8),
        .MEM_FILE (DMEM_FILE)
    ) u_dmem (
        .clk       (clk),
        .MemRead   (MemRead),
        .MemWrite  (MemWrite),
        .addr      (alu_result),
        .write_data(read_data2),
        .read_data (mem_read_data)
    );

    // ------------------------------------------------------------------
    // 5. Escritura en el registro
    // ------------------------------------------------------------------

    // Mux3 (MemtoReg): resultado de la ALU o dato de memoria
    mux2 #(.WIDTH(32)) u_mux3 (
        .in0(alu_result),
        .in1(mem_read_data),
        .sel(MemtoReg),
        .out(write_data)
    );

    // ------------------------------------------------------------------
    // Siguiente PC: PC + 4, beq (Mux4) o j (Mux5)
    // ------------------------------------------------------------------
    next_pc_logic u_next_pc (
        .pc         (pc_out),
        .instr_index(instr_index),
        .imm32      (imm32),
        .Branch     (Branch),
        .Zero       (Zero),
        .Jump       (Jump),
        .pc_plus4   (pc_plus4),
        .next_pc    (next_pc)
    );

endmodule
