// Explicación de cada captura de formas de onda (docs/assets/waveforms/<archivo>.png).
// La clave es el nombre del archivo sin extensión (tb_<prueba>, en minúsculas): guarda la
// captura con ese nombre y la explicación aparece debajo. El orden de aquí es el del reporte.
// Las capturas de #16 a #20 son de ModelSim (sim/<prueba>.do) y las de #21 a #24 de GTKWave
// (scripts/run_all.sh <prueba> --wave); de estas hay dos por prueba (tb_<prueba>_<parte>.png). ModelSim marca el eje en ps: 15000 ps = 15 ns.
// Tiempos con el reloj de tb_base: la instrucción k va de 5 + 10k ns a 15 + 10k ns.

export const explicacionOndas = {
  tb_humo_inicio: {
    titulo: 'Prueba de humo (tb_humo): los tres addi y la primera vuelta',
    puntos: [
      'Ciclos 0 a 2 (10 a 35 ns): los tres addi (antes li) escriben $t0 = 10, $t1 = 0 y $t2 = 0 con RegWrite = 1. El valor aparece en el registro al empezar el ciclo siguiente, porque se escribe en el flanco de subida.',
      'Ciclo 3 (35 a 45 ns): beq $t1, $t0 compara 0 con 10. La ALU resta (alu_result = -10), Zero = 0 y next_pc = 0x10, así que no salta. Branch = 1 y RegWrite = 0.',
      'Ciclos 4 a 6 (45 a 75 ns): el cuerpo del ciclo. add deja la suma en 0, addi sube $t1 a 1 y j (Jump = 1) pone next_pc = 0x0C para regresar al inicio del ciclo.',
      'Zero también vale 1 cuando la ALU da 0 en otras instrucciones (los addi con 0 o el j), pero solo cambia el PC cuando Branch = 1.',
    ],
  },
  tb_humo_final: {
    titulo: 'Prueba de humo (tb_humo): última vuelta, salida, sw y lw',
    puntos: [
      'Ciclos 39 a 42 (395 a 435 ns): última vuelta con i = 9. add lleva la suma de 36 a 45, addi sube $t1 a 10 y j regresa a 0x0C.',
      'Ciclo 43 (435 a 445 ns): beq compara 10 con 10. alu_result = 0, Zero = 1 y Branch = 1, así que next_pc = 0x1C (end) y el programa sale del ciclo.',
      'Ciclo 44 (445 a 455 ns): sw guarda $t2 = 45 en Mem[0x00] (MemWrite = 1). Ciclo 45 (455 a 465 ns): lw lo vuelve a leer y MemtoReg = 1 manda el dato de memoria a $t3 = 45.',
      'Desde el ciclo 46 (465 ns) el PC se queda en 0x24: beq $zero, $zero, -1 salta a sí misma. Fueron 46 instrucciones: 3 addi, 10 vueltas de 4, el beq tomado, sw y lw.',
    ],
  },
  tb_addsub: {
    titulo: 'add y sub (tb_addsub)',
    puntos: [
      'Las cuatro instrucciones son tipo R: RegDst = 1, RegWrite = 1 y ALUOp = 010. alu_control usa funct para elegir ALUCtrl = 010 (add) o 110 (sub).',
      'read_data1 y alu_b son los operandos (alu_b es read_data2 porque ALUSrc = 0) y write_reg es rd: 11, 12, 13 y 14, es decir $t3 a $t6.',
      'Cada resultado aparece en su registro al empezar el ciclo siguiente: 12, -13, 2 y -2. La resta negativa da 0xFFFFFFFE, que es -2 en complemento a 2.',
      'En el ciclo 4 (45 ns) empieza el fin del programa (beq): RegWrite baja a 0 y ALUOp cambia a 001.',
    ],
  },
  tb_andor: {
    titulo: 'and y or (tb_andor)',
    puntos: [
      'ALUCtrl alterna entre 000 (and) y 001 (or) según funct. Con 0x0F0F00FF y 0x00FF0F0F, and deja 0x000F000F (solo los bits en 1 en los dos) y or deja 0x0FFF0FFF.',
      'Ciclo 2 (25 a 35 ns): and con $zero da 0, así que Zero = 1. Como Branch = 0, el PC avanza a 0x0C igual que siempre.',
      'Ciclo 3 (35 a 45 ns): or con $zero copia $t1 en $t6 = 0x00FF0F0F sin cambiarlo. alu_b vale 0 desde el ciclo 2 porque rt es $zero.',
    ],
  },
  tb_slt: {
    titulo: 'slt y escritura en $zero (tb_slt)',
    puntos: [
      'ALUCtrl = 111 (slt) en los ciclos 0 a 3: la ALU resta y alu_result vale 1 o 0 según el signo, corregido por desbordamiento.',
      'Ciclo 0 (10 a 15 ns): -3 < 2, alu_result = 1. Ciclo 1 (15 a 25 ns): 2 < -3, alu_result = 0. Comparando sin signo saldría al revés, porque -3 es 0xFFFFFFFD.',
      'Ciclo 3 (35 a 45 ns): 0x80000000 < 0x7FFFFFFF da 1 aunque la resta da 0x00000001: la resta se desborda y la ALU lo corrige.',
      'Ciclo 4 (45 a 55 ns): add $zero tiene RegWrite = 1, write_reg = 0 y alu_result = -1, pero $zero sigue en 0. En el ciclo 5 se lee $zero (read_data1 = 0) y $s0 queda en 2.',
    ],
  },
  tb_j: {
    titulo: 'j: destino y siguiente PC (tb_j)',
    puntos: [
      'Ciclo 1 (15 a 25 ns): j adelante. Jump = 1 y next_pc = 0x18 = {pc_plus4[31:28], index 6, 00}; en el flanco de 25 ns el PC salta de 0x04 a 0x18.',
      'RegWrite y MemWrite valen 0 durante los dos j: $t0, $t1, $t2 y Mem[0x00] no cambian en esos flancos.',
      'Ciclo 3 (35 a 45 ns): j atras. next_pc = 0x10 (index 4) y el PC regresa de 0x1C a 0x10.',
      'Las instrucciones de 0x08 y 0x0C nunca aparecen en pc_out: $t0 se queda en 1 y Mem[0x00] en 0. Desde el ciclo 5 (55 ns) el programa queda en 0x14.',
    ],
  },
  tb_addi_slti_registros: {
    titulo: 'addi y slti (tb_addi_slti): registros',
    puntos: [
      'Los registros de la prueba durante todo el programa. reg_t0 = 0x0000000A (10) y reg_t1 = 0xFFFFFFFD (-3) son los operandos y no cambian.',
      'En 15 ns reg_t2 queda en 5 (addi $t2, $t0, -5). El 5, 0, 5 entre 5 y 15 ns es el ciclo de reset: la instrucción 0 escribe una vez durante el reset, tb_base recarga los registros y la instrucción se ejecuta de verdad en el flanco de 15 ns.',
      'En 25 ns reg_t3 = 0xFFFFFFFF (addi $t3, $zero, -1) y en 35 ns reg_t4 = 1 (slti: -3 < 4).',
      'En 45 ns reg_t5 pasa de 7 a 0 (slti: 10 < -2 es falso). Empieza en 7 para que se vea que slti sí escribe el 0.',
      'En 55 ns reg_t6 = 1 (slti: -3 < -2). El marcador (29.69 ns) está en slti $t4, cuando $t4 todavía vale 0: se escribe en el flanco de 35 ns.',
    ],
  },
  tb_addi_slti_extension: {
    titulo: 'addi y slti (tb_addi_slti): extensión con signo',
    puntos: [
      'ExtOp vale 0 en todo el programa: el extensor copia el bit 15 de imm16 en los 16 bits altos de imm32.',
      '0 a 15 ns, addi $t2, $t0, -5: imm16 = FFFB y imm32 = FFFFFFFB (-5). alu_result = 10 + (-5) = 5.',
      '15 a 25 ns, addi $t3, $zero, -1: FFFF da FFFFFFFF y alu_result = 0 + (-1) = FFFFFFFF.',
      '25 a 35 ns, slti $t4, $t1, 4: 0004 da 00000004 (bit 15 en 0, los bits altos quedan en 0) y alu_result = 1.',
      '35 a 55 ns, los dos slti con -2: FFFE da FFFFFFFE. alu_result = 0 para 10 < -2 y 1 para -3 < -2. Si el inmediato se extendiera con ceros valdría 65534 y el primero daría 1.',
      'Desde 55 ns, beq $zero, $zero, -1: FFFF da FFFFFFFF (-1) y alu_result = 0 - 0 = 0.',
    ],
  },
  tb_andi_ori_registros: {
    titulo: 'andi y ori (tb_andi_ori): registros',
    puntos: [
      'reg_t0 = 0xFFFFFFFF y reg_t1 = 0x12345678 son los operandos: tienen bits en 1 en la mitad alta, así un error de extensión se notaría ahí.',
      'En 15 ns reg_t2 = 0x00008000 (andi $t2, $t0, 0x8000). El 8000, 0, 8000 entre 5 y 15 ns es el ciclo de reset.',
      'En 25 ns reg_t3 = 0x00005070 (andi con 0xF0F0), en 35 ns reg_t4 = 0x00008000 (ori $zero con 0x8000) y en 45 ns reg_t5 = 0x1234FFFF (ori con 0xFFFF).',
      'Ningún resultado tiene FFFF en la mitad alta: con extensión con signo saldrían 0xFFFF8000, 0x12345070, 0xFFFF8000 y 0xFFFFFFFF.',
    ],
  },
  tb_andi_ori_extension: {
    titulo: 'andi y ori (tb_andi_ori): extensión con ceros',
    puntos: [
      'ExtOp = 1 de 0 a 45 ns (las cuatro andi y ori) y baja a 0 en 45 ns, con el beq del final.',
      '0 a 15 ns, andi $t2, $t0, 0x8000: imm16 = 8000 da imm32 = 00008000 y alu_result = FFFFFFFF & 00008000 = 00008000.',
      '15 a 25 ns, andi $t3, $t1, 0xF0F0: 0000F0F0 y alu_result = 00005070.',
      '25 a 35 ns, ori $t4, $zero, 0x8000 (donde está el marcador, 31.25 ns): imm32 = 00008000 y alu_result = 00008000.',
      '35 a 45 ns, ori $t5, $t1, 0xFFFF: imm32 = 0000FFFF y alu_result = 1234FFFF.',
      'Desde 45 ns el mismo imm16 = FFFF sale como FFFFFFFF porque ExtOp ya vale 0 (beq). Es la comparación directa entre las dos extensiones.',
    ],
  },
  tb_lw_sw_sw: {
    titulo: 'lw y sw (tb_lw_sw): sw $t1, 0($s0)',
    puntos: [
      'De 0 a 15 ns se ejecuta sw $t1, 0($s0): MemWrite = 1 y RegWrite = 0. alu_result = read_data1 + 0 = 0x20 es la dirección, y read_data2 = CAFEBABE es el dato que se guarda.',
      'mem_020 pasa a CAFEBABE en el flanco de 15 ns. El CAFEBABE, 0, CAFEBABE de 5 a 15 ns es el ciclo de reset: la escritura del reset se borra cuando tb_base recarga la memoria. El marcador (4.34 ns) cae en ese ciclo, con mem_020 todavía en 0.',
      '35 a 45 ns, sw $t3, 8($s0): MemWrite = 1 otra vez, dirección 0x28 y dato read_data2 = 55667788.',
      'En los dos sw, RegWrite = 0: no se escribe ningún registro aunque la ALU calcule un valor.',
    ],
  },
  tb_lw_sw_lw: {
    titulo: 'lw y sw (tb_lw_sw): lw $t2, 4($s0)',
    puntos: [
      'Marcador en 18.74 ns, dentro de lw $t2, 4($s0) (15 a 25 ns): MemWrite = 0 y RegWrite = 1.',
      'read_data1 = 0x20 ($s0) más el desplazamiento 4 da alu_result = 0x24, y la memoria entrega mem_read_data = 11223344, que es lo que queda en $t2.',
      '25 a 35 ns, lw $t3, -4($s0): alu_result = 0x1C (desplazamiento negativo) y mem_read_data = 55667788.',
      '45 a 55 ns, lw $t4, 0($s0): alu_result = 0x20 y mem_read_data = CAFEBABE, el dato que guardó el primer sw.',
      'read_data2 en un lw es el valor de rt antes de escribirlo y no se usa: MemWrite = 0.',
    ],
  },
  tb_beq_tomado: {
    titulo: 'beq (tb_beq): salto tomado',
    puntos: [
      'Marcador en 21.05 ns, dentro de beq $t0, $t1, 2 en 0x04 (15 a 25 ns): Zero = 1 porque 7 - 7 = 0, así que next_pc = 0x10 en lugar de pc_plus4 = 0x08 (0x08 + 4·2 = 0x10).',
      '0 a 15 ns, beq $t0, $t2, 2 en 0x00: 7 - 3 ≠ 0, Zero = 0 y next_pc = pc_plus4 = 0x04 (no tomado).',
      'reg_s0 y reg_s1 se quedan en 0 todo el tiempo: los addi de 0x08 y 0x0C que el salto se brinca nunca se ejecutan.',
      'Siempre que Zero = 0, next_pc = pc_plus4. Cuando el salto se toma, next_pc es distinto: 0x10 en 15 a 25 ns, 0x10 otra vez hacia atrás en 45 a 55 ns y 0x1C en 65 a 75 ns.',
    ],
  },
  tb_beq_ciclo: {
    titulo: 'beq (tb_beq): ciclo, no tomado y hacia atrás',
    puntos: [
      'Las mismas señales que la captura anterior; el marcador (62.33 ns) está en addi $t3 de la segunda vuelta (0x10), por eso Zero = 0 y next_pc = pc_plus4 = 0x14.',
      '35 a 45 ns, beq $t3, $t4, 1 en 0x14 con $t3 = 1 y $t4 = 2: Zero = 0 y next_pc = pc_plus4 = 0x18 (no tomado).',
      '45 a 55 ns, beq $zero, $zero, -3 en 0x18: Zero = 1 y next_pc = 0x1C - 12 = 0x10 (tomado hacia atrás), mientras pc_plus4 = 0x1C.',
      '65 a 75 ns, el mismo beq de 0x14 con $t3 = 2 = $t4: Zero = 1 y next_pc = 0x1C (sale del ciclo). Desde 75 ns el programa se queda en 0x1C.',
    ],
  },
}
