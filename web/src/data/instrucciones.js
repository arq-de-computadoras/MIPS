// Las 13 instrucciones obligatorias (codificación clásica de Patterson y Hennessy).

export const instrucciones = [
  { mnem: 'add',  formato: 'R', opcode: '000000', funct: '100000', sintaxis: 'add rd, rs, rt',  operacion: 'rd = rs + rt' },
  { mnem: 'sub',  formato: 'R', opcode: '000000', funct: '100010', sintaxis: 'sub rd, rs, rt',  operacion: 'rd = rs − rt' },
  { mnem: 'and',  formato: 'R', opcode: '000000', funct: '100100', sintaxis: 'and rd, rs, rt',  operacion: 'rd = rs AND rt' },
  { mnem: 'or',   formato: 'R', opcode: '000000', funct: '100101', sintaxis: 'or rd, rs, rt',   operacion: 'rd = rs OR rt' },
  { mnem: 'slt',  formato: 'R', opcode: '000000', funct: '101010', sintaxis: 'slt rd, rs, rt',  operacion: 'rd = 1 si rs < rt (con signo); si no, 0' },
  { mnem: 'addi', formato: 'I', opcode: '001000', funct: null, sintaxis: 'addi rt, rs, imm', operacion: 'rt = rs + imm (extensión con signo)' },
  { mnem: 'slti', formato: 'I', opcode: '001010', funct: null, sintaxis: 'slti rt, rs, imm', operacion: 'rt = 1 si rs < imm (con signo); si no, 0' },
  { mnem: 'andi', formato: 'I', opcode: '001100', funct: null, sintaxis: 'andi rt, rs, imm', operacion: 'rt = rs AND imm (extensión con ceros)' },
  { mnem: 'ori',  formato: 'I', opcode: '001101', funct: null, sintaxis: 'ori rt, rs, imm',  operacion: 'rt = rs OR imm (extensión con ceros)' },
  { mnem: 'lw',   formato: 'I', opcode: '100011', funct: null, sintaxis: 'lw rt, imm(rs)',   operacion: 'rt = Mem[rs + imm]' },
  { mnem: 'sw',   formato: 'I', opcode: '101011', funct: null, sintaxis: 'sw rt, imm(rs)',   operacion: 'Mem[rs + imm] = rt' },
  { mnem: 'beq',  formato: 'I', opcode: '000100', funct: null, sintaxis: 'beq rs, rt, imm',  operacion: 'si rs = rt: PC = PC + 4 + imm × 4; si no: PC + 4' },
  { mnem: 'j',    formato: 'J', opcode: '000010', funct: null, sintaxis: 'j destino',        operacion: 'PC = {PC+4[31:28], index, 00}' },
]

// Campos de cada formato: [nombre, bits]
export const formatos = {
  R: [['opcode', 6], ['rs', 5], ['rt', 5], ['rd', 5], ['shamt', 5], ['funct', 6]],
  I: [['opcode', 6], ['rs', 5], ['rt', 5], ['inmediato', 16]],
  J: [['opcode', 6], ['index', 26]],
}
