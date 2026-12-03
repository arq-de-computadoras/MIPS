# Formas de onda: cómo generarlas y qué muestran

Evidencias de simulación de las pruebas por instrucción (issues #21 a #24). Las capturas están en `docs/assets/waveforms/`.

## Herramientas

Se usan **Icarus Verilog** (compila y simula) y **GTKWave** (muestra las formas de onda), las mismas que usan `scripts/run_all.sh` y `scripts/run_all.ps1`.

| Sistema | Instalación |
|---|---|
| CachyOS / Arch | `sudo pacman -S iverilog gtkwave` |
| Ubuntu / Debian | `sudo apt install iverilog gtkwave` |
| Windows | Instalador de Icarus Verilog (incluye GTKWave): https://bleyer.org/icarus/ ; marcar "Add executable folder(s) to the user PATH" |

## Generar y abrir una forma de onda

Desde la raíz del repositorio:

```bash
./scripts/run_all.sh beq --wave          # Linux
.\scripts\run_all.ps1 beq -Wave          # Windows
```

El script compila, simula, deja el `.vcd` en `build/` y abre GTKWave. Si existe `waves/<prueba>.gtkw`, GTKWave abre con las señales ya agrupadas y en el formato correcto (hex, decimal con signo o binario). Sin el script:

```bash
gtkwave build/tb_beq.vcd waves/beq.gtkw
```

| Prueba | Sesión | Captura |
|---|---|---|
| addi / slti (#21) | `waves/addi_slti.gtkw` | `docs/assets/waveforms/tb_addi_slti.png` |
| andi / ori (#22) | `waves/andi_ori.gtkw` | `docs/assets/waveforms/tb_andi_ori.png` |
| lw / sw (#23) | `waves/lw_sw.gtkw` | `docs/assets/waveforms/tb_lw_sw.png` |
| beq (#24) | `waves/beq.gtkw` | `docs/assets/waveforms/tb_beq.png` |

## Tomar la captura

1. En GTKWave: **Time → Zoom → Zoom Best Fit** (o el botón de lupa con recuadro) para ver toda la simulación.
2. Opcional: clic en la zona de ondas para poner el cursor en una instrucción. La columna *Signals* muestra el valor de cada señal en ese instante.
3. Capturar la ventana: en CachyOS con KDE, `Meta + Shift + Print` o Spectacle; en Hyprland, `grim -g "$(slurp)" captura.png`; en Windows, `Win + Shift + S`.
4. Guardar como `docs/assets/waveforms/tb_<prueba>.png` (sustituye la actual).

Para agregar una señal que no esté: buscarla en el panel **SST** (izquierda) dentro de `tb_<prueba> → tb → dut`, seleccionarla y pulsar **Append**. Para cambiar el formato: clic derecho → **Data Format** (Hex, Signed Decimal, Binary). Para guardar la sesión: **File → Write Save File** sobre `waves/<prueba>.gtkw`.

> Los arreglos `regs` y `mem` no se guardan en el `.vcd`. Por eso cada testbench declara copias (`reg_t0`, `mem_020`, …) de los registros y palabras de memoria que usa la prueba; esas sí aparecen en GTKWave.

## Cómo leer las capturas

- Cada instrucción ocupa un periodo de reloj (10 ns). Las señales combinacionales (controles, `imm32`, `alu_result`, `next_pc`) cambian en cuanto cambia `pc_out`; los registros, la memoria y el PC se actualizan en el **flanco de subida** siguiente.
- **Ciclo de reset (0 a 15 ns):** la instrucción 0 ya está en curso durante el reset y puede escribir una vez. Después, `tb_base` vuelve a cargar registros y memoria desde los archivos de `mem/tests/`, así que el valor regresa al estado inicial y la instrucción 0 se ejecuta "de verdad" en el primer flanco tras el reset. Por eso en algunas capturas un registro cambia, vuelve a 0 y cambia otra vez al inicio. Es esperado y no afecta las revisiones.
- Orden de los controles: RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, Jump, ExtOp, ALUOp. ALUCtrl: `000` AND, `001` OR, `010` suma, `110` resta, `111` slt.

### addi y slti (#21) — `tb_addi_slti.png`

- **ExtOp = 0** en las cinco instrucciones: el extensor copia el bit 15 en los 16 bits altos. `imm16 = FFFB` sale como `imm32 = -5`, y `FFFE` como `-2`.
- **ALUSrc = 1**: el segundo operando de la ALU (`alu_b`) es `imm32`, no `read_data2`.
- **RegDst = 0**: se escribe en `rt` (`write_reg` = 10, 11, 12, 13, 14).
- `addi $t2, $t0, -5`: ALUCtrl `010` (suma), `alu_result = 10 + (-5) = 5` → `reg_t2 = 5`.
- `addi $t3, $zero, -1`: `alu_result = -1` → `reg_t3 = 0xFFFFFFFF`.
- `slti $t4, $t1, 4`: ALUOp `101`, ALUCtrl `111` (slt): `-3 < 4` → `reg_t4 = 1`.
- `slti $t5, $t0, -2`: `10 < -2` es falso → `reg_t5` pasa de 7 a **0**. Si el inmediato se extendiera con ceros valdría 65534 y el resultado sería 1; por eso este caso prueba la extensión con signo.
- `slti $t6, $t1, -2`: `-3 < -2` → `reg_t6 = 1`.

### andi y ori (#22) — `tb_andi_ori.png`

- **ExtOp = 1** en las cuatro instrucciones: los 16 bits altos de `imm32` son 0 aunque el bit 15 del inmediato sea 1 (`8000` → `00008000`, `FFFF` → `0000FFFF`).
- `andi $t2, $t0, 0x8000`: ALUCtrl `000` (AND), `FFFFFFFF & 00008000 = 00008000`. Con extensión con signo daría `FFFF8000`.
- `andi $t3, $t1, 0xF0F0`: `12345678 & 0000F0F0 = 00005070`.
- `ori $t4, $zero, 0x8000`: ALUCtrl `001` (OR), `00000000 | 00008000 = 00008000`.
- `ori $t5, $t1, 0xFFFF`: `12345678 | 0000FFFF = 1234FFFF`; la mitad alta de `$t1` se conserva.

### lw y sw (#23) — `tb_lw_sw.png`

- En las cinco instrucciones **ALUSrc = 1**, **ExtOp = 0** y ALUCtrl `010`: `alu_result = read_data1 + imm32` es la **dirección de byte** (`$s0 = 0x20` más el desplazamiento).
- `sw $t1, 0($s0)`: **MemWrite = 1**, **RegWrite = 0**. Dirección `0x20`; `read_data2 = CAFEBABE` es el dato. En el flanco, `mem_020` pasa de `00000000` a `CAFEBABE`.
- `lw $t2, 4($s0)`: **MemRead = 1**, **MemtoReg = 1**, **RegWrite = 1**. Dirección `0x24`, `mem_read_data = 11223344`; Mux3 manda ese valor a `write_data` y se guarda en `reg_t2`.
- `lw $t3, -4($s0)`: `imm32 = -4`, dirección `0x20 − 4 = 0x1C` → `reg_t3 = 55667788`.
- `sw $t3, 8($s0)`: dirección `0x28`; `mem_028` pasa a `55667788`.
- `lw $t4, 0($s0)`: lee de `0x20` el `CAFEBABE` que guardó el primer `sw` → `reg_t4 = CAFEBABE`.

### beq (#24) — `tb_beq.png`

- En cada `beq`: **Branch = 1**, **RegWrite = 0**, ALUOp `001` y ALUCtrl `110` (resta). La ALU calcula `rs − rt`; **Zero = 1** cuando son iguales.
- `next_pc` = `pc_plus4` si Zero = 0, o `pc_plus4 + 4·imm32` si Zero = 1.
- `beq $t0, $t2, 2` (PC 0x00): `7 − 3 = 4`, Zero = 0 → `next_pc = 0x04` (**no tomado**).
- `beq $t0, $t1, 2` (PC 0x04): `7 − 7 = 0`, Zero = 1 → `next_pc = 0x08 + 8 = 0x10` (**tomado**). El PC salta de `0x04` a `0x10` y `reg_s0`, `reg_s1` siguen en 0 porque 0x08 y 0x0C no se ejecutan.
- `addi $t3, $t3, 1` (PC 0x10) incrementa el contador; `beq $t3, $t4, 1` (PC 0x14) no se toma con `$t3 = 1`.
- `beq $zero, $zero, -3` (PC 0x18): `imm32 = -3`, `next_pc = 0x1C − 12 = 0x10` (**hacia atrás**).
- En la segunda vuelta `$t3 = 2 = $t4`, Zero = 1 y `next_pc = 0x1C`, donde termina el programa.
