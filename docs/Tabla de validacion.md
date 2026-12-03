# Tabla de validación

<!-- Archivo generado por scripts/tabla_validacion.mjs a partir de web/src/data/pruebas.js. No editar a mano. -->

Una fila por caso de prueba, ejecutado en el procesador completo (`mips_top`) con el testbench base (`tb/tb_base.v`).
Controles: se listan los que valen 1 y ALUOp; el resto vale 0. ALUCtrl es la salida de alu_control.

**Resumen:** 28 casos pasan, 0 fallan, 0 pendientes. Instrucciones obligatorias con al menos un caso que pasa: 13 de 13.

| # | Instr. | Caso | Ensamblador | Código máquina | PC y estado inicial | Controles esperados | Esperado | Observado | Resultado |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `add` | Dos positivos | `add $t3, $t0, $t1` | `0x01095820` | PC = 0x00; $t0 = 7, $t1 = 5 | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=010 (add)` | $t3 = 12 | $t3 = 12 (0x0000000C); PC = 0x04 | PASA |
| 2 | `add` | Con un negativo | `add $t4, $t0, $t2` | `0x010A6020` | PC = 0x04; $t0 = 7, $t2 = -20 | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=010 (add)` | $t4 = -13 | $t4 = -13 (0xFFFFFFF3); PC = 0x08 | PASA |
| 3 | `sub` | Resultado positivo | `sub $t5, $t0, $t1` | `0x01096822` | PC = 0x08; $t0 = 7, $t1 = 5 | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=110 (sub)` | $t5 = 2 | $t5 = 2 (0x00000002); PC = 0x0C | PASA |
| 4 | `sub` | Resultado negativo | `sub $t6, $t1, $t0` | `0x01287022` | PC = 0x0C; $t1 = 5, $t0 = 7 | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=110 (sub)` | $t6 = -2 | $t6 = -2 (0xFFFFFFFE); PC = 0x10 | PASA |
| 5 | `and` | Patrones de bits | `and $t3, $t0, $t1` | `0x01095824` | PC = 0x00; $t0 = 0x0F0F00FF, $t1 = 0x00FF0F0F | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=000 (and)` | $t3 = 0x000F000F | $t3 = 0x000F000F; Zero = 0; PC = 0x04 | PASA |
| 6 | `or` | Patrones de bits | `or $t4, $t0, $t1` | `0x01096025` | PC = 0x04; $t0 = 0x0F0F00FF, $t1 = 0x00FF0F0F | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=001 (or)` | $t4 = 0x0FFF0FFF | $t4 = 0x0FFF0FFF; Zero = 0; PC = 0x08 | PASA |
| 7 | `and` | Con $zero (resultado 0) | `and $t5, $t0, $zero` | `0x01006824` | PC = 0x08; $t0 = 0x0F0F00FF | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=000 (and)` | $t5 = 0; Zero = 1 sin saltar | $t5 = 0x00000000; Zero = 1; PC = 0x0C | PASA |
| 8 | `or` | Con $zero (no cambia) | `or $t6, $t1, $zero` | `0x01207025` | PC = 0x0C; $t1 = 0x00FF0F0F | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=001 (or)` | $t6 = 0x00FF0F0F | $t6 = 0x00FF0F0F; Zero = 0; PC = 0x10 | PASA |
| 9 | `slt` | Verdadero con un negativo | `slt $t2, $t0, $t1` | `0x0109502A` | PC = 0x00; $t0 = -3, $t1 = 2 | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=111 (slt)` | $t2 = 1 (sin signo sería 0) | $t2 = 1; PC = 0x04 | PASA |
| 10 | `slt` | Falso | `slt $t3, $t1, $t0` | `0x0128582A` | PC = 0x04; $t1 = 2, $t0 = -3 | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=111 (slt)` | $t3 = 0 (sin signo sería 1) | $t3 = 0; PC = 0x08 | PASA |
| 11 | `slt` | Iguales | `slt $t4, $t1, $t1` | `0x0129602A` | PC = 0x08; $t1 = 2 | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=111 (slt)` | $t4 = 0 | $t4 = 0; PC = 0x0C | PASA |
| 12 | `slt` | Resta con desbordamiento | `slt $t5, $t6, $t7` | `0x01CF682A` | PC = 0x0C; $t6 = 0x80000000, $t7 = 0x7FFFFFFF | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; ALUCtrl=111 (slt)` | $t5 = 1 | $t5 = 1; PC = 0x10 | PASA |
| 13 | `add` | Escritura en $zero | `add $zero, $t0, $t1` | `0x01090020` | PC = 0x10; $t0 = -3, $t1 = 2 | `RegDst=1, RegWrite=1, ALUOp=010, resto en 0; write_reg=0` | $zero = 0 (se ignora -1) | $zero = 0; luego add $s0, $zero, $t1 lee 0 y deja $s0 = 2 | PASA |
| 14 | `j` | Hacia adelante | `j adelante (0x18)` | `0x08000006` | PC = 0x04; registros y memoria en 0 salvo $t0 = 1 | `Jump=1, resto en 0 (RegWrite=0, MemWrite=0)` | next_pc = {0x0, 0x0000006, 00} = 0x18 | PC = 0x18; 0 registros y 0 palabras de memoria cambiadas | PASA |
| 15 | `j` | Hacia atrás | `j atras (0x10)` | `0x08000004` | PC = 0x1C; $t0 = 1, $t1 = 5 | `Jump=1, resto en 0 (RegWrite=0, MemWrite=0)` | next_pc = {0x0, 0x0000004, 00} = 0x10 | PC = 0x10; 0 registros y 0 palabras de memoria cambiadas | PASA |
| 16 | `addi` | Inmediato negativo | `addi $t2, $t0, -5` | `0x210AFFFB` | PC = 0x00; $t0 = 10 | `ALUSrc=1, RegWrite=1, ALUOp=000, resto en 0; ALUCtrl=010 (add)` | imm32 = 0xFFFFFFFB; $t2 = 5; PC = 0x04 | imm32 = 0xFFFFFFFB; $t2 = 5; PC = 0x04 | PASA |
| 17 | `slti` | Verdadero | `slti $t4, $t1, 4` | `0x292C0004` | PC = 0x08; $t1 = -3 | `ALUSrc=1, RegWrite=1, ALUOp=101, resto en 0; ALUCtrl=111 (slt)` | -3 < 4: $t4 = 1; PC = 0x0C | $t4 = 1; PC = 0x0C | PASA |
| 18 | `slti` | Falso con inmediato negativo | `slti $t5, $t0, -2` | `0x290DFFFE` | PC = 0x0C; $t0 = 10; $t5 = 7 | `ALUSrc=1, RegWrite=1, ALUOp=101, resto en 0; ALUCtrl=111 (slt)` | imm32 = 0xFFFFFFFE; 10 < -2: $t5 = 0; PC = 0x10 | imm32 = 0xFFFFFFFE; $t5 = 0; PC = 0x10 | PASA |
| 19 | `slti` | Verdadero con inmediato negativo | `slti $t6, $t1, -2` | `0x292EFFFE` | PC = 0x10; $t1 = -3 | `ALUSrc=1, RegWrite=1, ALUOp=101, resto en 0; ALUCtrl=111 (slt)` | -3 < -2: $t6 = 1 | imm32 = 0xFFFFFFFE; $t6 = 1 | PASA |
| 20 | `andi` | Inmediato con bit 15 = 1 | `andi $t2, $t0, 0x8000` | `0x310A8000` | PC = 0x00; $t0 = 0xFFFFFFFF | `ALUSrc=1, RegWrite=1, ExtOp=1, ALUOp=011, resto en 0; ALUCtrl=000 (and)` | imm32 = 0x00008000; $t2 = 0x00008000; PC = 0x04 | imm32 = 0x00008000; $t2 = 0x00008000; PC = 0x04 | PASA |
| 21 | `ori` | Inmediato con bit 15 = 1 | `ori $t5, $t1, 0xFFFF` | `0x352DFFFF` | PC = 0x0C; $t1 = 0x12345678 | `ALUSrc=1, RegWrite=1, ExtOp=1, ALUOp=100, resto en 0; ALUCtrl=001 (or)` | imm32 = 0x0000FFFF; $t5 = 0x1234FFFF; PC = 0x10 | imm32 = 0x0000FFFF; $t5 = 0x1234FFFF; PC = 0x10 | PASA |
| 22 | `sw` | Almacenamiento de palabra | `sw $t1, 0($s0)` | `0xAE090000` | PC = 0x00; $s0 = 0x20; $t1 = 0xCAFEBABE; Mem[0x20] = 0 | `ALUSrc=1, MemWrite=1, ALUOp=000, resto en 0 (RegWrite=0); ALUCtrl=010 (add)` | dirección 0x20; Mem[0x20]: 0 → 0xCAFEBABE; PC = 0x04 | alu_result = 0x20; Mem[0x20] = 0xCAFEBABE; PC = 0x04 | PASA |
| 23 | `lw` | Carga de palabra | `lw $t2, 4($s0)` | `0x8E0A0004` | PC = 0x04; $s0 = 0x20; Mem[0x24] = 0x11223344 | `ALUSrc=1, MemtoReg=1, RegWrite=1, MemRead=1, ALUOp=000, resto en 0; ALUCtrl=010 (add)` | dirección 0x24; $t2 = 0x11223344; PC = 0x08 | alu_result = 0x24; mem_read_data = 0x11223344; $t2 = 0x11223344; PC = 0x08 | PASA |
| 24 | `lw` | Desplazamiento negativo | `lw $t3, -4($s0)` | `0x8E0BFFFC` | PC = 0x08; $s0 = 0x20; Mem[0x1C] = 0x55667788 | `ALUSrc=1, MemtoReg=1, RegWrite=1, MemRead=1, ALUOp=000, resto en 0; ALUCtrl=010 (add)` | imm32 = 0xFFFFFFFC; dirección 0x1C; $t3 = 0x55667788 | imm32 = 0xFFFFFFFC; alu_result = 0x1C; $t3 = 0x55667788 | PASA |
| 25 | `lw` | Lee lo que guardó sw | `lw $t4, 0($s0)` | `0x8E0C0000` | PC = 0x10; $s0 = 0x20; Mem[0x20] = 0xCAFEBABE (escrito por sw) | `ALUSrc=1, MemtoReg=1, RegWrite=1, MemRead=1, ALUOp=000, resto en 0; ALUCtrl=010 (add)` | $t4 = 0xCAFEBABE | mem_read_data = 0xCAFEBABE; $t4 = 0xCAFEBABE | PASA |
| 26 | `beq` | No tomado | `beq $t0, $t2, 2` | `0x110A0002` | PC = 0x00; $t0 = 7; $t2 = 3 | `Branch=1, ALUOp=001, resto en 0 (RegWrite=0); ALUCtrl=110 (sub)` | Zero = 0; PC = 0x04 | alu_result = 4; Zero = 0; PC = 0x04 | PASA |
| 27 | `beq` | Tomado | `beq $t0, $t1, 2` | `0x11090002` | PC = 0x04; $t0 = 7; $t1 = 7 | `Branch=1, ALUOp=001, resto en 0 (RegWrite=0); ALUCtrl=110 (sub)` | Zero = 1; PC = 0x04 + 4 + 4·2 = 0x10; 0x08 y 0x0C no se ejecutan | Zero = 1; next_pc = 0x10; PC = 0x10; $s0 = $s1 = 0 | PASA |
| 28 | `beq` | Tomado hacia atrás | `beq $zero, $zero, -3` | `0x1000FFFD` | PC = 0x18 | `Branch=1, ALUOp=001, resto en 0 (RegWrite=0); ALUCtrl=110 (sub)` | imm32 = 0xFFFFFFFD; PC = 0x18 + 4 − 12 = 0x10 | Zero = 1; next_pc = 0x10; PC = 0x10 | PASA |
