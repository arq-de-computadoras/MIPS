# Tabla de validación

<!-- Archivo generado por scripts/tabla_validacion.mjs a partir de web/src/data/pruebas.js. No editar a mano. -->

Una fila por caso de prueba, ejecutado en el procesador completo (`mips_top`) con el testbench base (`tb/tb_base.v`).
Los controles van en el orden RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch Jump ExtOp ALUOp; `x` = no importa (en la simulación vale 0).

**Resumen:** 13 casos pasan, 0 fallan, 8 pendientes. Instrucciones obligatorias con al menos un caso que pasa: 7 de 13 (faltan: add, sub, slt, or, and, j).

| # | Instr. | Caso | Ensamblador | Código máquina | PC y estado inicial | Controles esperados | Esperado | Observado | Resultado |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `add` | Suma | — | — | — | — | — | — | Pendiente |
| 2 | `sub` | Resta | — | — | — | — | — | — | Pendiente |
| 3 | `and` | AND bit a bit | — | — | — | — | — | — | Pendiente |
| 4 | `or` | OR bit a bit | — | — | — | — | — | — | Pendiente |
| 5 | `slt` | Verdadero | — | — | — | — | — | — | Pendiente |
| 6 | `slt` | Falso | — | — | — | — | — | — | Pendiente |
| 7 | `addi` | Inmediato negativo | `addi $t2, $t0, -5` | `0x210AFFFB` | PC = 0x00; $t0 = 10 | `RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=000` | imm32 = 0xFFFFFFFB; $t2 = 5; PC = 0x04 | imm32 = 0xFFFFFFFB; $t2 = 5; PC = 0x04 | PASA |
| 8 | `slti` | Verdadero | `slti $t4, $t1, 4` | `0x292C0004` | PC = 0x08; $t1 = -3 | `RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=101` | -3 < 4: $t4 = 1; PC = 0x0C | $t4 = 1; PC = 0x0C | PASA |
| 9 | `slti` | Falso con inmediato negativo | `slti $t5, $t0, -2` | `0x290DFFFE` | PC = 0x0C; $t0 = 10; $t5 = 7 | `RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=101` | imm32 = 0xFFFFFFFE; 10 < -2: $t5 = 0; PC = 0x10 | imm32 = 0xFFFFFFFE; $t5 = 0; PC = 0x10 | PASA |
| 10 | `andi` | Inmediato con bit 15 = 1 | `andi $t2, $t0, 0x8000` | `0x310A8000` | PC = 0x00; $t0 = 0xFFFFFFFF | `RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=1 ALUOp=011` | imm32 = 0x00008000; $t2 = 0x00008000; PC = 0x04 | imm32 = 0x00008000; $t2 = 0x00008000; PC = 0x04 | PASA |
| 11 | `ori` | Inmediato con bit 15 = 1 | `ori $t5, $t1, 0xFFFF` | `0x352DFFFF` | PC = 0x0C; $t1 = 0x12345678 | `RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=1 ALUOp=100` | imm32 = 0x0000FFFF; $t5 = 0x1234FFFF; PC = 0x10 | imm32 = 0x0000FFFF; $t5 = 0x1234FFFF; PC = 0x10 | PASA |
| 12 | `lw` | Carga de palabra | `lw $t2, 4($s0)` | `0x8E0A0004` | PC = 0x04; $s0 = 0x20; Mem[0x24] = 0x11223344 | `RegDst=0 ALUSrc=1 MemtoReg=1 RegWrite=1 MemRead=1 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=000` | dirección 0x24; $t2 = 0x11223344; PC = 0x08 | alu_result = 0x24; mem_read_data = 0x11223344; $t2 = 0x11223344; PC = 0x08 | PASA |
| 13 | `sw` | Almacenamiento de palabra | `sw $t1, 0($s0)` | `0xAE090000` | PC = 0x00; $s0 = 0x20; $t1 = 0xCAFEBABE; Mem[0x20] = 0 | `RegDst=x ALUSrc=1 MemtoReg=x RegWrite=0 MemRead=0 MemWrite=1 Branch=0 Jump=0 ExtOp=0 ALUOp=000` | dirección 0x20; Mem[0x20]: 0 → 0xCAFEBABE; PC = 0x04 | alu_result = 0x20; Mem[0x20] = 0xCAFEBABE; PC = 0x04 | PASA |
| 14 | `beq` | Tomado | `beq $t0, $t1, 2` | `0x11090002` | PC = 0x04; $t0 = 7; $t1 = 7 | `RegDst=x ALUSrc=0 MemtoReg=x RegWrite=0 MemRead=0 MemWrite=0 Branch=1 Jump=0 ExtOp=0 ALUOp=001` | Zero = 1; PC = 0x04 + 4 + 4·2 = 0x10; 0x08 y 0x0C no se ejecutan | Zero = 1; next_pc = 0x10; PC = 0x10; $s0 = $s1 = 0 | PASA |
| 15 | `beq` | No tomado | `beq $t0, $t2, 2` | `0x110A0002` | PC = 0x00; $t0 = 7; $t2 = 3 | `RegDst=x ALUSrc=0 MemtoReg=x RegWrite=0 MemRead=0 MemWrite=0 Branch=1 Jump=0 ExtOp=0 ALUOp=001` | Zero = 0; PC = 0x04 | alu_result = 4; Zero = 0; PC = 0x04 | PASA |
| 16 | `j` | Salto incondicional | — | — | — | — | — | — | Pendiente |
| 17 | `add` | Escritura en $zero | — | — | — | — | — | — | Pendiente |
| 18 | `lw` | Desplazamiento negativo | `lw $t3, -4($s0)` | `0x8E0BFFFC` | PC = 0x08; $s0 = 0x20; Mem[0x1C] = 0x55667788 | `RegDst=0 ALUSrc=1 MemtoReg=1 RegWrite=1 MemRead=1 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=000` | imm32 = 0xFFFFFFFC; dirección 0x1C; $t3 = 0x55667788 | imm32 = 0xFFFFFFFC; alu_result = 0x1C; $t3 = 0x55667788 | PASA |
| 19 | `lw` | Lee lo que guardó sw | `lw $t4, 0($s0)` | `0x8E0C0000` | PC = 0x10; $s0 = 0x20; Mem[0x20] = 0xCAFEBABE (escrito por sw) | `RegDst=0 ALUSrc=1 MemtoReg=1 RegWrite=1 MemRead=1 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=000` | $t4 = 0xCAFEBABE | mem_read_data = 0xCAFEBABE; $t4 = 0xCAFEBABE | PASA |
| 20 | `beq` | Tomado hacia atrás | `beq $zero, $zero, -3` | `0x1000FFFD` | PC = 0x18 | `RegDst=x ALUSrc=0 MemtoReg=x RegWrite=0 MemRead=0 MemWrite=0 Branch=1 Jump=0 ExtOp=0 ALUOp=001` | imm32 = 0xFFFFFFFD; PC = 0x18 + 4 − 12 = 0x10 | Zero = 1; next_pc = 0x10; PC = 0x10 | PASA |
| 21 | `slti` | Verdadero con inmediato negativo | `slti $t6, $t1, -2` | `0x292EFFFE` | PC = 0x10; $t1 = -3 | `RegDst=0 ALUSrc=1 MemtoReg=0 RegWrite=1 MemRead=0 MemWrite=0 Branch=0 Jump=0 ExtOp=0 ALUOp=101` | -3 < -2: $t6 = 1 | imm32 = 0xFFFFFFFE; $t6 = 1 | PASA |
