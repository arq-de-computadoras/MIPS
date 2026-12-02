// Camino de cada instrucción por el datapath.
// nets / blks / ctrl son los nombres data-net y data-blk de docs/assets/diagrama.svg
// (los pone scripts/generar_diagrama.py). Si se renombra un cable allá, se renombra aquí.
//   nets: cables de datos que usa la instrucción
//   blks: bloques por los que pasa
//   ctrl: señales de control en 1 (y ALUOp cuando se usa la ALU)
import { decodPorMnem, operacionAlu } from './control.js'

const BUSQUEDA = {
  nets: ['pc_out', 'pc_out_npc', 'const4', 'pc_plus4', 'instruction', 'bus_up', 'opcode', 'next_pc'],
  blks: ['u_pc', 'u_imem', 'u_control', 'npc_add4', 'npc_mux5'],
}
const SECUENCIAL = { nets: ['pc_plus4_seq', 'mux4_out'], blks: ['npc_mux4'] }

const paso = (etapa, texto) => ({ etapa, texto })
const pasoBusqueda = paso('Búsqueda', 'u_pc entrega pc_out, u_imem devuelve la instrucción guardada en esa dirección y next_pc_logic calcula pc_plus4 = PC + 4.')

const simbolo = { add: '+', sub: '−', and: 'AND', or: 'OR' }
const opTexto = (op, a, b) => (op === 'slt' ? `1 si ${a} < ${b} (con signo); si no, 0` : `${a} ${simbolo[op]} ${b}`)

function tipoR(mnem) {
  const d = decodPorMnem[mnem]
  const op = operacionAlu[d.ALUCtrl]
  return {
    nets: ['bus_low', 'bus_funct', 'rs', 'rt', 'rt_rr2', 'rd', 'funct', 'write_reg', 'read_data1', 'read_data2', 'read_data2_mux', 'alu_b', 'aluctrl', 'alu_result', 'alu_result_wb', 'write_data'],
    blks: ['u_regfile', 'u_mux1', 'u_mux2', 'u_alu_control', 'u_alu', 'u_mux3'],
    ctrl: ['c_regdst', 'c_regwrite', 'c_aluop'],
    secuencial: true,
    resultado: `rd = ${opTexto(op, 'rs', 'rt')}`,
    pasos: [
      pasoBusqueda,
      paso('Decodificación', `opcode ${d.opcode} es tipo R: control_unit pone RegDst = 1, RegWrite = 1 y ALUOp = 010. u_regfile lee rs y rt (read_data1 y read_data2).`),
      paso('Ejecución', `Mux2 deja pasar read_data2 (ALUSrc = 0). alu_control ve funct ${d.funct} y da ALUCtrl = ${d.ALUCtrl} (${op}). u_alu calcula alu_result = ${opTexto(op, 'rs', 'rt')}.`),
      paso('Memoria', 'No se usa: MemRead = 0 y MemWrite = 0.'),
      paso('Escritura', 'Mux3 elige alu_result (MemtoReg = 0) y Mux1 elige rd (RegDst = 1). En el flanco de subida se escribe rd y el PC toma pc_plus4.'),
    ],
  }
}

function tipoIAlu(mnem) {
  const d = decodPorMnem[mnem]
  const op = operacionAlu[d.ALUCtrl]
  const ceros = d.c.ExtOp === 1
  return {
    nets: ['bus_low', 'rs', 'rt', 'rt_mux', 'imm16', 'imm32', 'imm32_mux', 'write_reg', 'read_data1', 'alu_b', 'aluctrl', 'alu_result', 'alu_result_wb', 'write_data'],
    blks: ['u_regfile', 'u_mux1', 'u_sign_ext', 'u_mux2', 'u_alu_control', 'u_alu', 'u_mux3'],
    ctrl: ['c_alusrc', 'c_regwrite', 'c_aluop', ...(ceros ? ['c_extop'] : [])],
    secuencial: true,
    resultado: `rt = ${opTexto(op, 'rs', 'imm32')}`,
    pasos: [
      pasoBusqueda,
      paso('Decodificación', `opcode ${d.opcode}: control_unit pone ALUSrc = 1, RegWrite = 1, RegDst = 0, ExtOp = ${d.c.ExtOp} y ALUOp = ${d.ALUOp}. u_regfile lee rs y sign_ext extiende imm16 ${ceros ? 'con ceros' : 'con signo'} a imm32.`),
      paso('Ejecución', `Mux2 deja pasar imm32 (ALUSrc = 1). alu_control traduce ALUOp ${d.ALUOp} a ALUCtrl ${d.ALUCtrl} (${op}) sin mirar funct. u_alu calcula alu_result = ${opTexto(op, 'rs', 'imm32')}.`),
      paso('Memoria', 'No se usa: MemRead = 0 y MemWrite = 0.'),
      paso('Escritura', 'Mux3 elige alu_result (MemtoReg = 0) y Mux1 elige rt (RegDst = 0). En el flanco de subida se escribe rt y el PC toma pc_plus4.'),
    ],
  }
}

export const caminos = {
  add: tipoR('add'), sub: tipoR('sub'), and: tipoR('and'), or: tipoR('or'), slt: tipoR('slt'),
  addi: tipoIAlu('addi'), slti: tipoIAlu('slti'), andi: tipoIAlu('andi'), ori: tipoIAlu('ori'),
  lw: {
    nets: ['bus_low', 'rs', 'rt', 'rt_mux', 'imm16', 'imm32', 'imm32_mux', 'write_reg', 'read_data1', 'alu_b', 'aluctrl', 'alu_result', 'alu_result_mem', 'mem_read_data', 'write_data'],
    blks: ['u_regfile', 'u_mux1', 'u_sign_ext', 'u_mux2', 'u_alu_control', 'u_alu', 'u_dmem', 'u_mux3'],
    ctrl: ['c_alusrc', 'c_memtoreg', 'c_regwrite', 'c_memread', 'c_aluop'],
    secuencial: true,
    resultado: 'rt = Mem[rs + imm32]',
    pasos: [
      pasoBusqueda,
      paso('Decodificación', 'opcode 100011: control_unit pone ALUSrc = 1, MemtoReg = 1, RegWrite = 1, MemRead = 1 y ALUOp = 000. u_regfile lee rs (la base) y sign_ext extiende el desplazamiento con signo.'),
      paso('Ejecución', 'Mux2 deja pasar imm32 y u_alu suma rs + imm32 (ALUCtrl 010). El resultado es la dirección de byte.'),
      paso('Memoria', 'u_dmem lee la palabra en alu_result (MemRead = 1) y la entrega en mem_read_data.'),
      paso('Escritura', 'Mux3 elige mem_read_data (MemtoReg = 1) y Mux1 elige rt. En el flanco de subida se escribe rt y el PC toma pc_plus4.'),
    ],
  },
  sw: {
    nets: ['bus_low', 'rs', 'rt', 'rt_rr2', 'imm16', 'imm32', 'imm32_mux', 'read_data1', 'read_data2', 'read_data2_mem', 'alu_b', 'aluctrl', 'alu_result', 'alu_result_mem'],
    blks: ['u_regfile', 'u_sign_ext', 'u_mux2', 'u_alu_control', 'u_alu', 'u_dmem'],
    ctrl: ['c_alusrc', 'c_memwrite', 'c_aluop'],
    secuencial: true,
    resultado: 'Mem[rs + imm32] = rt',
    pasos: [
      pasoBusqueda,
      paso('Decodificación', 'opcode 101011: control_unit pone ALUSrc = 1, MemWrite = 1, RegWrite = 0 y ALUOp = 000. u_regfile lee rs (la base) y rt (el dato a guardar).'),
      paso('Ejecución', 'Mux2 deja pasar imm32 y u_alu suma rs + imm32: la dirección de byte.'),
      paso('Memoria', 'u_dmem recibe la dirección en addr y read_data2 en write_data. En el flanco de subida guarda la palabra (MemWrite = 1).'),
      paso('Escritura', 'No escribe registros (RegWrite = 0). El PC toma pc_plus4.'),
    ],
  },
  beq: {
    nets: ['bus_low', 'rs', 'rt', 'rt_rr2', 'read_data1', 'read_data2', 'read_data2_mux', 'alu_b', 'aluctrl', 'zero', 'imm16', 'imm32', 'imm32_br', 'imm_sl2', 'pc_plus4_br', 'branch_target', 'take_branch'],
    blks: ['u_regfile', 'u_mux2', 'u_sign_ext', 'u_alu_control', 'u_alu', 'npc_sl2b', 'npc_addb', 'npc_and'],
    ctrl: ['c_branch', 'c_aluop'],
    secuencial: true,
    resultado: 'si rs = rt: PC = PC + 4 + imm32 × 4; si no: PC + 4',
    pasos: [
      pasoBusqueda,
      paso('Decodificación', 'opcode 000100: control_unit pone Branch = 1, ALUSrc = 0 y ALUOp = 001, sin escrituras. u_regfile lee rs y rt; sign_ext extiende el desplazamiento con signo.'),
      paso('Ejecución', 'u_alu resta rs − rt (ALUCtrl 110) y Zero vale 1 si son iguales. Al mismo tiempo next_pc_logic calcula branch_target = pc_plus4 + (imm32 << 2).'),
      paso('Memoria', 'No se usa.'),
      paso('Escritura', 'No escribe registros. Si Branch y Zero valen 1, Mux4 elige branch_target; si no, pc_plus4. El PC toma ese valor en el flanco de subida.'),
    ],
  },
  j: {
    nets: ['bus_top', 'instr_index', 'jidx28', 'pc_plus4_hi', 'jump_target'],
    blks: ['npc_sl2j', 'npc_concat'],
    ctrl: ['c_jump'],
    secuencial: false,
    resultado: 'PC = {pc_plus4[31:28], instr_index, 00}',
    pasos: [
      pasoBusqueda,
      paso('Decodificación', 'opcode 000010: control_unit pone Jump = 1 y deja en 0 todas las demás señales de 1 bit. No se escriben registros ni memoria.'),
      paso('Ejecución', 'La ALU no interviene. next_pc_logic arma jump_target: instr_index << 2 da 28 bits y los 4 bits altos vienen de pc_plus4.'),
      paso('Memoria', 'No se usa.'),
      paso('Escritura', 'No escribe registros. Mux5 elige jump_target (Jump = 1) y el PC lo toma en el flanco de subida.'),
    ],
  },
}

// Conjunto final que se resalta en el diagrama
export function resaltado(mnem) {
  const c = caminos[mnem]
  const base = c.secuencial ? [BUSQUEDA, SECUENCIAL] : [BUSQUEDA]
  return {
    nets: new Set([...base.flatMap((b) => b.nets), ...c.nets, ...c.ctrl]),
    blks: new Set([...base.flatMap((b) => b.blks), ...c.blks]),
  }
}

// Resumen de qué partes usa cada instrucción (tabla imprimible)
export function usos(mnem) {
  const c = caminos[mnem]
  const d = decodPorMnem[mnem]
  return {
    leeRegistros: c.nets.includes('read_data2') ? 'rs y rt' : c.nets.includes('read_data1') ? 'rs' : null,
    extensor: c.blks.includes('u_sign_ext') ? (d.c.ExtOp === 1 ? 'ceros' : 'signo') : null,
    alu: c.blks.includes('u_alu') ? operacionAlu[d.ALUCtrl] : null,
    memoria: d.c.MemRead === 1 ? 'lee' : d.c.MemWrite === 1 ? 'escribe' : null,
    escribe: d.c.RegWrite === 1 ? (d.c.RegDst === 1 ? 'rd' : 'rt') : null,
    siguientePc: d.c.Jump === 1 ? 'jump_target' : d.c.Branch === 1 ? 'branch_target o PC + 4' : 'PC + 4',
  }
}
