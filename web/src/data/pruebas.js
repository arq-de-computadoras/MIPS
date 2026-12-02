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
  { nombre: 'ejemplo_base',        cubre: 'Ejemplo del testbench base: add, sw, lw y beq sobre el procesador completo', resultado: '—', estado: 'pendiente', nota: 'Por subir al repositorio' },
  { nombre: 'add / sub',           cubre: 'Suma y resta con positivos y negativos', resultado: '—', estado: 'pendiente' },
  { nombre: 'and / or',            cubre: 'Operaciones lógicas con patrones de bits', resultado: '—', estado: 'pendiente' },
  { nombre: 'slt y $zero',         cubre: 'slt verdadero y falso; escritura en $zero', resultado: '—', estado: 'pendiente' },
  { nombre: 'j',                   cubre: 'Destino del salto y siguiente PC', resultado: '—', estado: 'pendiente' },
  { nombre: 'addi / slti',         cubre: 'Inmediato negativo; slti verdadero y falso', resultado: '—', estado: 'pendiente' },
  { nombre: 'andi / ori',          cubre: 'Inmediato con bit 15 = 1 (extensión con ceros)', resultado: '—', estado: 'pendiente' },
  { nombre: 'lw / sw',             cubre: 'Dirección calculada y contenido de memoria', resultado: '—', estado: 'pendiente' },
  { nombre: 'beq',                 cubre: 'Salto tomado y no tomado', resultado: '—', estado: 'pendiente' },
]

// Tabla de validación (entregable 3). Llenar cada fila al terminar su prueba.
// resultado: 'pasa' | 'falla' | 'pendiente'
const fila = (instr, caso) => ({ instr, caso, ensamblador: '', codigo: '', estadoInicial: '', controles: '', esperado: '', observado: '', resultado: 'pendiente' })

export const validacion = [
  fila('add', 'Suma'),
  fila('sub', 'Resta'),
  fila('and', 'AND bit a bit'),
  fila('or', 'OR bit a bit'),
  fila('slt', 'Verdadero'),
  fila('slt', 'Falso'),
  fila('addi', 'Inmediato negativo'),
  fila('slti', 'Verdadero'),
  fila('slti', 'Falso con inmediato negativo'),
  fila('andi', 'Inmediato con bit 15 = 1'),
  fila('ori', 'Inmediato con bit 15 = 1'),
  fila('lw', 'Carga de palabra'),
  fila('sw', 'Almacenamiento de palabra'),
  fila('beq', 'Tomado'),
  fila('beq', 'No tomado'),
  fila('j', 'Salto incondicional'),
  fila('add', 'Escritura en $zero'),
]
