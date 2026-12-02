// Explicación de cada módulo del datapath (nombres y puertos de docs/Interfaces.md).
// tipo: cómo se comporta en el ciclo. Lo combinacional responde en el mismo ciclo;
// lo síncrono solo cambia en el flanco de subida del reloj.

export const modulos = [
  {
    nombre: 'pc', instancia: 'u_pc', archivo: 'src/pc.v', tipo: 'Síncrono',
    hace: 'Registro de 32 bits con la dirección de byte de la instrucción actual. En cada flanco de subida toma next_pc. Con reset (síncrono, activo en alto) vuelve a 0x00000000.',
    entradas: 'clk, reset, next_pc[31:0]', salidas: 'pc_out[31:0]',
  },
  {
    nombre: 'instruction_memory', instancia: 'u_imem', archivo: 'src/instruction_memory.v', tipo: 'Combinacional, solo lectura',
    hace: '256 palabras de 32 bits precargadas con $readmemh. Devuelve la palabra mem[addr[9:2]]: como el PC es una dirección de byte, el índice es la dirección entre 4.',
    entradas: 'addr[31:0]', salidas: 'instruction[31:0]',
  },
  {
    nombre: 'control_unit', instancia: 'u_control', archivo: 'src/control_unit.v', tipo: 'Combinacional',
    hace: 'Primer nivel de decodificación. Con el opcode (instruction[31:26]) genera nueve señales de 1 bit y ALUOp de 3 bits. Un opcode no soportado deja todo en 0: no escribe nada y no salta.',
    entradas: 'opcode[5:0]', salidas: 'RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, Jump, ExtOp, ALUOp[2:0]',
  },
  {
    nombre: 'register_file', instancia: 'u_regfile', archivo: 'src/register_file.v', tipo: 'Lectura combinacional, escritura síncrona',
    hace: '32 registros de 32 bits. Lee dos a la vez (rs y rt) y escribe uno en el flanco de subida cuando RegWrite = 1. $zero se lee siempre como 0 y nunca se escribe.',
    entradas: 'clk, RegWrite, read_reg1[4:0], read_reg2[4:0], write_reg[4:0], write_data[31:0]', salidas: 'read_data1[31:0], read_data2[31:0]',
  },
  {
    nombre: 'sign_ext', instancia: 'u_sign_ext', archivo: 'src/sign_ext.v', tipo: 'Combinacional',
    hace: 'Extiende el inmediato de 16 a 32 bits. Con ExtOp = 0 copia el bit 15 en los 16 bits altos (con signo: addi, slti, lw, sw, beq). Con ExtOp = 1 los rellena con ceros (andi, ori).',
    entradas: 'imm16[15:0], ExtOp', salidas: 'imm32[31:0]',
  },
  {
    nombre: 'mux2', instancia: 'u_mux1, u_mux2, u_mux3', archivo: 'src/mux2.v', tipo: 'Combinacional',
    hace: 'Multiplexor de 2 entradas con ancho parametrizable (WIDTH). Mux1 (5 bits, RegDst) elige el registro destino entre rt y rd. Mux2 (32 bits, ALUSrc) elige el segundo operando de la ALU. Mux3 (32 bits, MemtoReg) elige el dato que se escribe en el registro.',
    entradas: 'in0, in1, sel', salidas: 'out',
  },
  {
    nombre: 'alu_control', instancia: 'u_alu_control', archivo: 'src/alu_control.v', tipo: 'Combinacional',
    hace: 'Segundo nivel de decodificación. ALUOp dice qué operación toca; solo cuando ALUOp = 010 (tipo R) mira el campo funct para elegir entre add, sub, and, or y slt.',
    entradas: 'ALUOp[2:0], funct[5:0]', salidas: 'ALUCtrl[2:0]',
  },
  {
    nombre: 'alu', instancia: 'u_alu', archivo: 'src/alu.v', tipo: 'Combinacional',
    hace: 'Hace and, or, add, sub y slt sobre 32 bits con un solo sumador: para sub y slt invierte B y suma 1. slt compara con signo y toma en cuenta el desbordamiento. Zero = 1 cuando el resultado es 0; la usa beq.',
    entradas: 'alu_a[31:0], alu_b[31:0], ALUCtrl[2:0]', salidas: 'alu_result[31:0], Zero',
  },
  {
    nombre: 'data_memory', instancia: 'u_dmem', archivo: 'src/data_memory.v', tipo: 'Lectura combinacional, escritura síncrona',
    hace: '256 palabras de 32 bits (1 KB). sw escribe en el flanco de subida cuando MemWrite = 1. lw lee mem[addr[9:2]] cuando MemRead = 1; si no, entrega 0. En simulación avisa si la dirección no está alineada a 4.',
    entradas: 'clk, addr[31:0], write_data[31:0], MemRead, MemWrite', salidas: 'read_data[31:0]',
  },
  {
    nombre: 'next_pc_logic', instancia: 'u_next_pc', archivo: 'src/next_pc_logic.v', tipo: 'Combinacional',
    hace: 'Calcula PC + 4, el destino de beq (PC + 4 + imm32 × 4) y el de j ({PC+4[31:28], instr_index, 00}). Mux4 elige el destino de beq cuando Branch y Zero valen 1; Mux5 elige el de j cuando Jump = 1.',
    entradas: 'pc, instr_index[25:0], imm32, Branch, Zero, Jump', salidas: 'pc_plus4, next_pc',
  },
  {
    nombre: 'mips_top', instancia: '(nivel superior)', archivo: 'src/mips_top.v', tipo: 'Estructural',
    hace: 'Conecta todos los módulos con los nombres de la sección 8 del contrato. Solo tiene clk y reset; los archivos de precarga se eligen con los parámetros IMEM_FILE, DMEM_FILE y REGS_FILE.',
    entradas: 'clk, reset', salidas: '(ninguna; el estado se observa por jerarquía)',
  },
]
