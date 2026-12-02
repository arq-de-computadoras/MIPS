// Decodificación de las 13 instrucciones: lo que producen control_unit y alu_control.
// Los valores salen de simular src/control_unit.v y src/alu_control.v con cada opcode y funct.
// 'x' = no importa (contrato, sección 7). En el RTL esas señales valen 0, para que no
// aparezcan valores X en las formas de onda.

export const senales = ['RegDst', 'ALUSrc', 'MemtoReg', 'RegWrite', 'MemRead', 'MemWrite', 'Branch', 'Jump', 'ExtOp']

export const operacionAlu = { '000': 'and', '001': 'or', '010': 'add', '110': 'sub', '111': 'slt' }

const R = (mnem, funct, ALUCtrl) => ({
  mnem, opcode: '000000', funct, ALUOp: '010', ALUCtrl,
  c: { RegDst: 1, ALUSrc: 0, MemtoReg: 0, RegWrite: 1, MemRead: 0, MemWrite: 0, Branch: 0, Jump: 0, ExtOp: 'x' },
})

export const decodificacion = [
  R('add', '100000', '010'),
  R('sub', '100010', '110'),
  R('and', '100100', '000'),
  R('or',  '100101', '001'),
  R('slt', '101010', '111'),
  { mnem: 'addi', opcode: '001000', funct: null, ALUOp: '000', ALUCtrl: '010',
    c: { RegDst: 0, ALUSrc: 1, MemtoReg: 0, RegWrite: 1, MemRead: 0, MemWrite: 0, Branch: 0, Jump: 0, ExtOp: 0 } },
  { mnem: 'slti', opcode: '001010', funct: null, ALUOp: '101', ALUCtrl: '111',
    c: { RegDst: 0, ALUSrc: 1, MemtoReg: 0, RegWrite: 1, MemRead: 0, MemWrite: 0, Branch: 0, Jump: 0, ExtOp: 0 } },
  { mnem: 'andi', opcode: '001100', funct: null, ALUOp: '011', ALUCtrl: '000',
    c: { RegDst: 0, ALUSrc: 1, MemtoReg: 0, RegWrite: 1, MemRead: 0, MemWrite: 0, Branch: 0, Jump: 0, ExtOp: 1 } },
  { mnem: 'ori', opcode: '001101', funct: null, ALUOp: '100', ALUCtrl: '001',
    c: { RegDst: 0, ALUSrc: 1, MemtoReg: 0, RegWrite: 1, MemRead: 0, MemWrite: 0, Branch: 0, Jump: 0, ExtOp: 1 } },
  { mnem: 'lw', opcode: '100011', funct: null, ALUOp: '000', ALUCtrl: '010',
    c: { RegDst: 0, ALUSrc: 1, MemtoReg: 1, RegWrite: 1, MemRead: 1, MemWrite: 0, Branch: 0, Jump: 0, ExtOp: 0 } },
  { mnem: 'sw', opcode: '101011', funct: null, ALUOp: '000', ALUCtrl: '010',
    c: { RegDst: 'x', ALUSrc: 1, MemtoReg: 'x', RegWrite: 0, MemRead: 0, MemWrite: 1, Branch: 0, Jump: 0, ExtOp: 0 } },
  { mnem: 'beq', opcode: '000100', funct: null, ALUOp: '001', ALUCtrl: '110',
    c: { RegDst: 'x', ALUSrc: 0, MemtoReg: 'x', RegWrite: 0, MemRead: 0, MemWrite: 0, Branch: 1, Jump: 0, ExtOp: 0 } },
  { mnem: 'j', opcode: '000010', funct: null, ALUOp: 'xxx', ALUCtrl: 'xxx',
    c: { RegDst: 'x', ALUSrc: 'x', MemtoReg: 'x', RegWrite: 0, MemRead: 0, MemWrite: 0, Branch: 0, Jump: 1, ExtOp: 'x' } },
]

export const decodPorMnem = Object.fromEntries(decodificacion.map((d) => [d.mnem, d]))
