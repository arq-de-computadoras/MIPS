// Testbenches del repositorio. Actualizar "resultado" y "estado" después de correr
// ./scripts/run_all.sh  o  .\scripts\run_all.ps1
// estado: 'pasa' | 'falla' | 'omitida' | 'pendiente'

export const testbenches = [
  { nombre: 'pc_imem',             cubre: 'PC y memoria de instrucciones: reset, avance y lectura del programa', resultado: '6/6',   estado: 'pasa' },
  { nombre: 'next_pc_logic',       cubre: 'Siguiente PC: PC + 4, beq tomado y no tomado, j', resultado: '8/8',   estado: 'pasa' },
  { nombre: 'control_unit',        cubre: 'Los 9 opcodes soportados y los 55 no soportados', resultado: '64/64', estado: 'pasa' },
  { nombre: 'data_memory',         cubre: 'Precarga, lectura con MemRead, escritura en el flanco de subida y enrollado de direcciones', resultado: '15/15', estado: 'pasa' },
  { nombre: 'control_dmem',        cubre: 'Unidad de control manejando la memoria de datos (sw, lw, tipo R, beq, j)', resultado: '11/11', estado: 'pasa' },
  { nombre: 'alu',                 cubre: 'and, or, add, sub y slt con signo; bandera Zero; desbordamiento en add, sub y slt', resultado: '27/27', estado: 'pasa' },
  { nombre: 'alu_control',         cubre: 'Los 5 funct de tipo R y cada ALUOp de tipo I con los 64 funct posibles', resultado: '15/15', estado: 'pasa' },
  { nombre: 'alu_path',            cubre: 'Unidad de control, control de la ALU y ALU conectados con las 13 instrucciones', resultado: '16/16', estado: 'pasa' },
  { nombre: 'register_file',       cubre: 'Precarga, dos lecturas a la vez, escritura en el flanco, $zero fijo, leer y escribir en el mismo ciclo y los 31 registros', resultado: '16/16', estado: 'pasa' },
  { nombre: 'sign_ext',            cubre: 'Extensión con signo y con ceros, incluidos los 65 536 inmediatos en los dos modos', resultado: '10/10', estado: 'pasa' },
  { nombre: 'mux2',                cubre: 'Multiplexor de 5 bits (Mux1) y de 32 bits (Mux2, Mux3)', resultado: '10/10', estado: 'pasa' },
  { nombre: 'exec_path',           cubre: 'Banco de registros, extensor, Mux1, Mux2, Mux3, control, ALU y memoria de datos ejecutando instrucciones', resultado: '13/13', estado: 'pasa' },
  { nombre: 'mips_top',            cubre: 'Procesador completo: el programa del equipo y otro que recorre todas las conexiones (memoria, beq tomado y no tomado, j)', resultado: '23/23', estado: 'pasa' },
  { nombre: 'pc_imem_extra',       cubre: 'Reset síncrono, carga de cualquier valor, bits bajos ignorados, última palabra y enrollado', resultado: '—', estado: 'pendiente', nota: 'Por subir al repositorio' },
  { nombre: 'next_pc_logic_extra', cubre: 'Offsets de beq 0, −1, máximo y mínimo; j con índice máximo; desbordamiento de PC + 4', resultado: '—', estado: 'pendiente', nota: 'Por subir al repositorio' },
  { nombre: 'fetch',               cubre: 'PC, memoria de instrucciones, siguiente PC y control conectados ejecutando un programa', resultado: '—', estado: 'pendiente', nota: 'Por subir al repositorio' },
  { nombre: 'ejemplo_base',        cubre: 'Ejemplo del testbench base: add, sw, lw y beq sobre el procesador completo', resultado: '17/17', estado: 'pasa' },
<<<<<<< HEAD
  { nombre: 'humo',                cubre: 'Prueba de humo: el ciclo de la diapositiva 28 (addi, beq, add, j) más sw y lw; el contador termina en 10, la suma en 45 y llega al fin en 46 instrucciones', resultado: '44/44', estado: 'pasa' },
  { nombre: 'addsub',              cubre: 'add con dos positivos y con un negativo; sub con resultado positivo y negativo', resultado: '47/47', estado: 'pasa' },
  { nombre: 'andor',               cubre: 'and y or con patrones de bits y con $zero (Zero = 1 sin saltar)', resultado: '50/50', estado: 'pasa' },
  { nombre: 'slt',                 cubre: 'slt verdadero con un negativo, falso, con iguales y con desbordamiento en la resta; intento de escribir en $zero', resultado: '52/52', estado: 'pasa' },
  { nombre: 'j',                   cubre: 'j hacia adelante y hacia atrás: next_pc = {PC+4[31:28], index, 00}; no cambia registros ni memoria', resultado: '25/25', estado: 'pasa' },
  { nombre: 'addi / slti',         cubre: 'Inmediato negativo; slti verdadero y falso', resultado: '—', estado: 'pendiente' },
  { nombre: 'andi / ori',          cubre: 'Inmediato con bit 15 = 1 (extensión con ceros)', resultado: '—', estado: 'pendiente' },
  { nombre: 'lw / sw',             cubre: 'Dirección calculada y contenido de memoria', resultado: '—', estado: 'pendiente' },
  { nombre: 'beq',                 cubre: 'Salto tomado y no tomado', resultado: '—', estado: 'pendiente' },
=======
  { nombre: 'add / sub',           cubre: 'Suma y resta con positivos y negativos', resultado: '—', estado: 'pendiente' },
  { nombre: 'and / or',            cubre: 'Operaciones lógicas con patrones de bits', resultado: '—', estado: 'pendiente' },
  { nombre: 'slt y $zero',         cubre: 'slt verdadero y falso; escritura en $zero', resultado: '—', estado: 'pendiente' },
  { nombre: 'j',                   cubre: 'Destino del salto y siguiente PC', resultado: '—', estado: 'pendiente' },
  { nombre: 'addi_slti',           cubre: 'addi con inmediato negativo; slti verdadero y falso, con inmediato positivo y negativo', resultado: '42/42', estado: 'pasa' },
  { nombre: 'andi_ori',            cubre: 'andi y ori con inmediato de bit 15 = 1: extensión con ceros, no con signo', resultado: '35/35', estado: 'pasa' },
  { nombre: 'lw_sw',               cubre: 'lw y sw: dirección calculada (con desplazamiento negativo), memoria antes y después, y lw de lo que guardó sw', resultado: '48/48', estado: 'pasa' },
  { nombre: 'beq',                 cubre: 'beq no tomado, tomado hacia adelante y hacia atrás; instrucciones saltadas sin ejecutar', resultado: '43/43', estado: 'pasa' },
>>>>>>> origin/main
]

// Tabla de validación (entregable 3). Llenar cada fila al terminar su prueba.
// resultado: 'pasa' | 'falla' | 'pendiente'
const fila = (instr, caso) => ({ instr, caso, ensamblador: '', codigo: '', estadoInicial: '', controles: '', esperado: '', observado: '', resultado: 'pendiente' })

export const validacion = [
<<<<<<< HEAD
  // tb_addsub (issue #17)
  { instr: 'add', caso: 'Dos positivos', ensamblador: 'add $t3, $t0, $t1', codigo: '0x01095820',
    estadoInicial: 'PC = 0x00; $t0 = 7, $t1 = 5', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=010 (add)', esperado: '$t3 = 12', observado: '$t3 = 12 (0x0000000C); PC = 0x04', resultado: 'pasa' },
  { instr: 'add', caso: 'Con un negativo', ensamblador: 'add $t4, $t0, $t2', codigo: '0x010A6020',
    estadoInicial: 'PC = 0x04; $t0 = 7, $t2 = -20', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=010 (add)', esperado: '$t4 = -13', observado: '$t4 = -13 (0xFFFFFFF3); PC = 0x08', resultado: 'pasa' },
  { instr: 'sub', caso: 'Resultado positivo', ensamblador: 'sub $t5, $t0, $t1', codigo: '0x01096822',
    estadoInicial: 'PC = 0x08; $t0 = 7, $t1 = 5', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=110 (sub)', esperado: '$t5 = 2', observado: '$t5 = 2 (0x00000002); PC = 0x0C', resultado: 'pasa' },
  { instr: 'sub', caso: 'Resultado negativo', ensamblador: 'sub $t6, $t1, $t0', codigo: '0x01287022',
    estadoInicial: 'PC = 0x0C; $t1 = 5, $t0 = 7', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=110 (sub)', esperado: '$t6 = -2', observado: '$t6 = -2 (0xFFFFFFFE); PC = 0x10', resultado: 'pasa' },
  // tb_andor (issue #18)
  { instr: 'and', caso: 'Patrones de bits', ensamblador: 'and $t3, $t0, $t1', codigo: '0x01095824',
    estadoInicial: 'PC = 0x00; $t0 = 0x0F0F00FF, $t1 = 0x00FF0F0F', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=000 (and)', esperado: '$t3 = 0x000F000F', observado: '$t3 = 0x000F000F; Zero = 0; PC = 0x04', resultado: 'pasa' },
  { instr: 'or', caso: 'Patrones de bits', ensamblador: 'or $t4, $t0, $t1', codigo: '0x01096025',
    estadoInicial: 'PC = 0x04; $t0 = 0x0F0F00FF, $t1 = 0x00FF0F0F', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=001 (or)', esperado: '$t4 = 0x0FFF0FFF', observado: '$t4 = 0x0FFF0FFF; Zero = 0; PC = 0x08', resultado: 'pasa' },
  { instr: 'and', caso: 'Con $zero (resultado 0)', ensamblador: 'and $t5, $t0, $zero', codigo: '0x01006824',
    estadoInicial: 'PC = 0x08; $t0 = 0x0F0F00FF', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=000 (and)', esperado: '$t5 = 0; Zero = 1 sin saltar', observado: '$t5 = 0x00000000; Zero = 1; PC = 0x0C', resultado: 'pasa' },
  { instr: 'or', caso: 'Con $zero (no cambia)', ensamblador: 'or $t6, $t1, $zero', codigo: '0x01207025',
    estadoInicial: 'PC = 0x0C; $t1 = 0x00FF0F0F', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=001 (or)', esperado: '$t6 = 0x00FF0F0F', observado: '$t6 = 0x00FF0F0F; Zero = 0; PC = 0x10', resultado: 'pasa' },
  // tb_slt (issue #19)
  { instr: 'slt', caso: 'Verdadero con un negativo', ensamblador: 'slt $t2, $t0, $t1', codigo: '0x0109502A',
    estadoInicial: 'PC = 0x00; $t0 = -3, $t1 = 2', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=111 (slt)', esperado: '$t2 = 1 (sin signo sería 0)', observado: '$t2 = 1; PC = 0x04', resultado: 'pasa' },
  { instr: 'slt', caso: 'Falso', ensamblador: 'slt $t3, $t1, $t0', codigo: '0x0128582A',
    estadoInicial: 'PC = 0x04; $t1 = 2, $t0 = -3', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=111 (slt)', esperado: '$t3 = 0 (sin signo sería 1)', observado: '$t3 = 0; PC = 0x08', resultado: 'pasa' },
  { instr: 'slt', caso: 'Iguales', ensamblador: 'slt $t4, $t1, $t1', codigo: '0x0129602A',
    estadoInicial: 'PC = 0x08; $t1 = 2', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=111 (slt)', esperado: '$t4 = 0', observado: '$t4 = 0; PC = 0x0C', resultado: 'pasa' },
  { instr: 'slt', caso: 'Resta con desbordamiento', ensamblador: 'slt $t5, $t6, $t7', codigo: '0x01CF682A',
    estadoInicial: 'PC = 0x0C; $t6 = 0x80000000, $t7 = 0x7FFFFFFF', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=111 (slt)', esperado: '$t5 = 1', observado: '$t5 = 1; PC = 0x10', resultado: 'pasa' },
  fila('addi', 'Inmediato negativo'),
  fila('slti', 'Verdadero'),
  fila('slti', 'Falso con inmediato negativo'),
  fila('andi', 'Inmediato con bit 15 = 1'),
  fila('ori', 'Inmediato con bit 15 = 1'),
  fila('lw', 'Carga de palabra'),
  fila('sw', 'Almacenamiento de palabra'),
  fila('beq', 'Tomado'),
  fila('beq', 'No tomado'),
  // tb_j (issue #20)
  { instr: 'j', caso: 'Hacia adelante', ensamblador: 'j adelante (0x18)', codigo: '0x08000006',
    estadoInicial: 'PC = 0x04; registros y memoria en 0 salvo $t0 = 1', controles: 'Jump=1, resto en 0 (RegWrite=0, MemWrite=0)', esperado: 'next_pc = {0x0, 0x0000006, 00} = 0x18', observado: 'PC = 0x18; 0 registros y 0 palabras de memoria cambiadas', resultado: 'pasa' },
  { instr: 'j', caso: 'Hacia atrás', ensamblador: 'j atras (0x10)', codigo: '0x08000004',
    estadoInicial: 'PC = 0x1C; $t0 = 1, $t1 = 5', controles: 'Jump=1, resto en 0 (RegWrite=0, MemWrite=0)', esperado: 'next_pc = {0x0, 0x0000004, 00} = 0x10', observado: 'PC = 0x10; 0 registros y 0 palabras de memoria cambiadas', resultado: 'pasa' },
  // tb_slt (issue #19)
  { instr: 'add', caso: 'Escritura en $zero', ensamblador: 'add $zero, $t0, $t1', codigo: '0x01090020',
    estadoInicial: 'PC = 0x10; $t0 = -3, $t1 = 2', controles: 'RegDst=1, RegWrite=1, ALUOp=010, resto en 0; write_reg=0', esperado: '$zero = 0 (se ignora -1)', observado: '$zero = 0; luego add $s0, $zero, $t1 lee 0 y deja $s0 = 2', resultado: 'pasa' },
=======
  fila('add', 'Suma'),
  fila('sub', 'Resta'),
  fila('and', 'AND bit a bit'),
  fila('or', 'OR bit a bit'),
  fila('slt', 'Verdadero'),
  fila('slt', 'Falso'),
  { instr: 'addi', caso: 'Inmediato negativo', ensamblador: 'addi $t2, $t0, -5', codigo: '0x210AFFFB', estadoInicial: 'PC = 0x00; $t0 = 10', controles: 'RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=000', esperado: 'imm32 = 0xFFFFFFFB; $t2 = 5; PC = 0x04', observado: 'imm32 = 0xFFFFFFFB; $t2 = 5; PC = 0x04', resultado: 'pasa' },
  { instr: 'slti', caso: 'Verdadero', ensamblador: 'slti $t4, $t1, 4', codigo: '0x292C0004', estadoInicial: 'PC = 0x08; $t1 = -3', controles: 'RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=101', esperado: '-3 < 4: $t4 = 1; PC = 0x0C', observado: '$t4 = 1; PC = 0x0C', resultado: 'pasa' },
  { instr: 'slti', caso: 'Falso con inmediato negativo', ensamblador: 'slti $t5, $t0, -2', codigo: '0x290DFFFE', estadoInicial: 'PC = 0x0C; $t0 = 10; $t5 = 7', controles: 'RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=101', esperado: 'imm32 = 0xFFFFFFFE; 10 < -2: $t5 = 0; PC = 0x10', observado: 'imm32 = 0xFFFFFFFE; $t5 = 0; PC = 0x10', resultado: 'pasa' },
  { instr: 'andi', caso: 'Inmediato con bit 15 = 1', ensamblador: 'andi $t2, $t0, 0x8000', codigo: '0x310A8000', estadoInicial: 'PC = 0x00; $t0 = 0xFFFFFFFF', controles: 'RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=1 ALUOp=011', esperado: 'imm32 = 0x00008000; $t2 = 0x00008000; PC = 0x04', observado: 'imm32 = 0x00008000; $t2 = 0x00008000; PC = 0x04', resultado: 'pasa' },
  { instr: 'ori', caso: 'Inmediato con bit 15 = 1', ensamblador: 'ori $t5, $t1, 0xFFFF', codigo: '0x352DFFFF', estadoInicial: 'PC = 0x0C; $t1 = 0x12345678', controles: 'RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=1 ALUOp=100', esperado: 'imm32 = 0x0000FFFF; $t5 = 0x1234FFFF; PC = 0x10', observado: 'imm32 = 0x0000FFFF; $t5 = 0x1234FFFF; PC = 0x10', resultado: 'pasa' },
  { instr: 'lw', caso: 'Carga de palabra', ensamblador: 'lw $t2, 4($s0)', codigo: '0x8E0A0004', estadoInicial: 'PC = 0x04; $s0 = 0x20; Mem[0x24] = 0x11223344', controles: 'RegDst=0 ALUSrc=1 MemtoReg=1 RegWrite=1 MemRead=1 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=000', esperado: 'dirección 0x24; $t2 = 0x11223344; PC = 0x08', observado: 'alu_result = 0x24; mem_read_data = 0x11223344; $t2 = 0x11223344; PC = 0x08', resultado: 'pasa' },
  { instr: 'sw', caso: 'Almacenamiento de palabra', ensamblador: 'sw $t1, 0($s0)', codigo: '0xAE090000', estadoInicial: 'PC = 0x00; $s0 = 0x20; $t1 = 0xCAFEBABE; Mem[0x20] = 0', controles: 'RegDst=x ALUSrc=1 MemtoReg=x RegWrite=0 MemRead=0 MemWrite=1 Branch=0 Jump=0 ExtOp=0 ALUOp=000', esperado: 'dirección 0x20; Mem[0x20]: 0 → 0xCAFEBABE; PC = 0x04', observado: 'alu_result = 0x20; Mem[0x20] = 0xCAFEBABE; PC = 0x04', resultado: 'pasa' },
  { instr: 'beq', caso: 'Tomado', ensamblador: 'beq $t0, $t1, 2', codigo: '0x11090002', estadoInicial: 'PC = 0x04; $t0 = 7; $t1 = 7', controles: 'RegDst=x ALUSrc=0 MemtoReg=x RegWrite=0 MemRead=0 MemWrite=0 Branch=1 Jump=0 ExtOp=0 ALUOp=001', esperado: 'Zero = 1; PC = 0x04 + 4 + 4·2 = 0x10; 0x08 y 0x0C no se ejecutan', observado: 'Zero = 1; next_pc = 0x10; PC = 0x10; $s0 = $s1 = 0', resultado: 'pasa' },
  { instr: 'beq', caso: 'No tomado', ensamblador: 'beq $t0, $t2, 2', codigo: '0x110A0002', estadoInicial: 'PC = 0x00; $t0 = 7; $t2 = 3', controles: 'RegDst=x ALUSrc=0 MemtoReg=x RegWrite=0 MemRead=0 MemWrite=0 Branch=1 Jump=0 ExtOp=0 ALUOp=001', esperado: 'Zero = 0; PC = 0x04', observado: 'alu_result = 4; Zero = 0; PC = 0x04', resultado: 'pasa' },
  fila('j', 'Salto incondicional'),
  fila('add', 'Escritura en $zero'),
  { instr: 'lw', caso: 'Desplazamiento negativo', ensamblador: 'lw $t3, -4($s0)', codigo: '0x8E0BFFFC', estadoInicial: 'PC = 0x08; $s0 = 0x20; Mem[0x1C] = 0x55667788', controles: 'RegDst=0 ALUSrc=1 MemtoReg=1 RegWrite=1 MemRead=1 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=000', esperado: 'imm32 = 0xFFFFFFFC; dirección 0x1C; $t3 = 0x55667788', observado: 'imm32 = 0xFFFFFFFC; alu_result = 0x1C; $t3 = 0x55667788', resultado: 'pasa' },
  { instr: 'lw', caso: 'Lee lo que guardó sw', ensamblador: 'lw $t4, 0($s0)', codigo: '0x8E0C0000', estadoInicial: 'PC = 0x10; $s0 = 0x20; Mem[0x20] = 0xCAFEBABE (escrito por sw)', controles: 'RegDst=0 ALUSrc=1 MemtoReg=1 RegWrite=1 MemRead=1 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=000', esperado: '$t4 = 0xCAFEBABE', observado: 'mem_read_data = 0xCAFEBABE; $t4 = 0xCAFEBABE', resultado: 'pasa' },
  { instr: 'beq', caso: 'Tomado hacia atrás', ensamblador: 'beq $zero, $zero, -3', codigo: '0x1000FFFD', estadoInicial: 'PC = 0x18', controles: 'RegDst=x ALUSrc=0 MemtoReg=x RegWrite=0 MemRead=0 MemWrite=0 Branch=1 Jump=0 ExtOp=0 ALUOp=001', esperado: 'imm32 = 0xFFFFFFFD; PC = 0x18 + 4 − 12 = 0x10', observado: 'Zero = 1; next_pc = 0x10; PC = 0x10', resultado: 'pasa' },
  { instr: 'slti', caso: 'Verdadero con inmediato negativo', ensamblador: 'slti $t6, $t1, -2', codigo: '0x292EFFFE', estadoInicial: 'PC = 0x10; $t1 = -3', controles: 'RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=101', esperado: '-3 < -2: $t6 = 1', observado: 'imm32 = 0xFFFFFFFE; $t6 = 1', resultado: 'pasa' },
>>>>>>> origin/main
]
