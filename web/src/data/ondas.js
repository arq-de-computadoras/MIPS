// Explicación de cada captura de formas de onda (docs/assets/waveforms/<archivo>.png).
// La clave es el nombre del archivo sin extensión: guarda la captura con ese nombre y la
// explicación aparece debajo. El orden de aquí es el del reporte.
// Tiempos con el reloj de tb_base: la instrucción k va de 5 + 10k ns a 15 + 10k ns.

export const explicacionOndas = {
  humo_inicio: {
    titulo: 'Prueba de humo (tb_humo): los tres addi y la primera vuelta',
    puntos: [
      'Ciclos 0 a 2 (10 a 35 ns): los tres addi (antes li) escriben $t0 = 10, $t1 = 0 y $t2 = 0 con RegWrite = 1. El valor aparece en el registro al empezar el ciclo siguiente, porque se escribe en el flanco de subida.',
      'Ciclo 3 (35 a 45 ns): beq $t1, $t0 compara 0 con 10. La ALU resta (alu_result = -10), Zero = 0 y next_pc = 0x10, así que no salta. Branch = 1 y RegWrite = 0.',
      'Ciclos 4 a 6 (45 a 75 ns): el cuerpo del ciclo. add deja la suma en 0, addi sube $t1 a 1 y j (Jump = 1) pone next_pc = 0x0C para regresar al inicio del ciclo.',
      'Zero también vale 1 cuando la ALU da 0 en otras instrucciones (los addi con 0 o el j), pero solo cambia el PC cuando Branch = 1.',
    ],
  },
  humo_salida: {
    titulo: 'Prueba de humo (tb_humo): última vuelta, salida, sw y lw',
    puntos: [
      'Ciclos 39 a 42 (395 a 435 ns): última vuelta con i = 9. add lleva la suma de 36 a 45, addi sube $t1 a 10 y j regresa a 0x0C.',
      'Ciclo 43 (435 a 445 ns): beq compara 10 con 10. alu_result = 0, Zero = 1 y Branch = 1, así que next_pc = 0x1C (end) y el programa sale del ciclo.',
      'Ciclo 44 (445 a 455 ns): sw guarda $t2 = 45 en Mem[0x00] (MemWrite = 1). Ciclo 45 (455 a 465 ns): lw lo vuelve a leer y MemtoReg = 1 manda el dato de memoria a $t3 = 45.',
      'Desde el ciclo 46 (465 ns) el PC se queda en 0x24: beq $zero, $zero, -1 salta a sí misma. Fueron 46 instrucciones: 3 addi, 10 vueltas de 4, el beq tomado, sw y lw.',
    ],
  },
  addsub: {
    titulo: 'add y sub (tb_addsub)',
    puntos: [
      'Las cuatro instrucciones son tipo R: RegDst = 1, RegWrite = 1 y ALUOp = 010. alu_control usa funct para elegir ALUCtrl = 010 (add) o 110 (sub).',
      'read_data1 y alu_b son los operandos (alu_b es read_data2 porque ALUSrc = 0) y write_reg es rd: 11, 12, 13 y 14, es decir $t3 a $t6.',
      'Cada resultado aparece en su registro al empezar el ciclo siguiente: 12, -13, 2 y -2. La resta negativa da 0xFFFFFFFE, que es -2 en complemento a 2.',
      'En el ciclo 4 (45 ns) empieza el fin del programa (beq): RegWrite baja a 0 y ALUOp cambia a 001.',
    ],
  },
  andor: {
    titulo: 'and y or (tb_andor)',
    puntos: [
      'ALUCtrl alterna entre 000 (and) y 001 (or) según funct. Con 0x0F0F00FF y 0x00FF0F0F, and deja 0x000F000F (solo los bits en 1 en los dos) y or deja 0x0FFF0FFF.',
      'Ciclo 2 (25 a 35 ns): and con $zero da 0, así que Zero = 1. Como Branch = 0, el PC avanza a 0x0C igual que siempre.',
      'Ciclo 3 (35 a 45 ns): or con $zero copia $t1 en $t6 = 0x00FF0F0F sin cambiarlo. alu_b vale 0 desde el ciclo 2 porque rt es $zero.',
    ],
  },
  slt: {
    titulo: 'slt y escritura en $zero (tb_slt)',
    puntos: [
      'ALUCtrl = 111 (slt) en los ciclos 0 a 3: la ALU resta y alu_result vale 1 o 0 según el signo, corregido por desbordamiento.',
      'Ciclo 0 (10 a 15 ns): -3 < 2, alu_result = 1. Ciclo 1 (15 a 25 ns): 2 < -3, alu_result = 0. Comparando sin signo saldría al revés, porque -3 es 0xFFFFFFFD.',
      'Ciclo 3 (35 a 45 ns): 0x80000000 < 0x7FFFFFFF da 1 aunque la resta da 0x00000001: la resta se desborda y la ALU lo corrige.',
      'Ciclo 4 (45 a 55 ns): add $zero tiene RegWrite = 1, write_reg = 0 y alu_result = -1, pero $zero sigue en 0. En el ciclo 5 se lee $zero (read_data1 = 0) y $s0 queda en 2.',
    ],
  },
  j: {
    titulo: 'j: destino y siguiente PC (tb_j)',
    puntos: [
      'Ciclo 1 (15 a 25 ns): j adelante. Jump = 1 y next_pc = 0x18 = {pc_plus4[31:28], index 6, 00}; en el flanco de 25 ns el PC salta de 0x04 a 0x18.',
      'RegWrite y MemWrite valen 0 durante los dos j: $t0, $t1, $t2 y Mem[0x00] no cambian en esos flancos.',
      'Ciclo 3 (35 a 45 ns): j atras. next_pc = 0x10 (index 4) y el PC regresa de 0x1C a 0x10.',
      'Las instrucciones de 0x08 y 0x0C nunca aparecen en pc_out: $t0 se queda en 1 y Mem[0x00] en 0. Desde el ciclo 5 (55 ns) el programa queda en 0x14.',
    ],
  },
}
