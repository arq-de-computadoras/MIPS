## Contrato de interfaces: datapath monociclo MIPS de 32 bits

Este documento fija los **nombres de módulos, archivos, puertos, anchos de bus y señales de control** del proyecto. Es el acuerdo del equipo: no se renombra nada sin actualizar este archivo y avisar al resto.

Estado de cada módulo: **Implementado** (código y testbench existentes) o **Pendiente** (nombre y puertos acordados aquí, código por escribir).

---

### 1. Convenciones generales

| Tema               | Convención                                                                                                                                                    |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Archivos           | `snake_case.v`, un módulo por archivo, el nombre del archivo es igual al del módulo.                                                                          |
| Señales de control | Nombres del diagrama, en CamelCase: `RegDst`, `ALUSrc`, `MemtoReg`, `RegWrite`, `MemRead`, `MemWrite`, `Branch`, `Jump`, `ALUOp`, y la señal extra `ExtOp`.   |
| Bandera de la ALU  | `Zero` (1 cuando el resultado es 0).                                                                                                                          |
| Señales de datos   | `snake_case` en minúsculas (`pc_out`, `alu_result`, `imm32`, ...).                                                                                            |
| Parámetros         | `MAYUSCULAS` (`ADDR_BITS`, `MEM_FILE`, ...).                                                                                                                  |
| Multiplexores      | Se nombran `Mux1` a `Mux5` (sección 5). Con `sel = 0` pasa `in0`; con `sel = 1` pasa `in1`.                                                                   |
| Reloj              | Un solo reloj `clk`. **Las escrituras de estado ocurren en el flanco de subida** (`posedge clk`). **Las lecturas son combinacionales.**                       |
| Reset              | Síncrono, activo en alto (`reset = 1`). Solo lo usa el `pc`, que vuelve a `0x00000000`.                                                                       |
| Estado de memoria  | Los archivos `.hex` se cargan con `$readmemh`, una palabra de 32 bits por línea, 8 dígitos hexadecimales, sin prefijo `0x`. Se permiten comentarios con `//`. |
| Rutas              | Las rutas de los archivos `.hex` son relativas a la raíz del repositorio (`mem/...`). **Toda simulación se lanza desde la raíz.**                             |

---

### 2. Decisiones de diseño

1. **Memoria de instrucciones por palabras de 32 bits.** Cada posición guarda una instrucción completa. El índice es `PC[31:2]` (es decir, PC / 4). Se descartan los 2 bits bajos del PC.
2. **Memoria de datos por palabras de 32 bits.** Mismo criterio: índice `addr[ADDR_BITS+1:2]`. Solo se usan direcciones alineadas a 4.
3. **Tamaño de ambas memorias:** 256 palabras (`ADDR_BITS = 8`, 1 KB). Si la dirección excede ese rango, se "enrolla" (se usan solo los bits bajos).
4. **El PC es una dirección de byte** alineada a 4; el avance secuencial es `PC + 4`.
5. **La lógica de siguiente PC es un módulo propio** (`next_pc_logic`), no vive dentro del top. Contiene el sumador `PC + 4`, el sumador del destino de `beq`, `Mux4` y `Mux5`.
6. **Sin ranura de retardo** en `beq` ni en `j` (modelo didáctico del proyecto): el salto es inmediato.
7. **Extensión del inmediato:** `ExtOp = 0` extiende con signo (addi, slti, lw, sw, beq); `ExtOp = 1` extiende con ceros (andi, ori).
8. **`$zero` (registro 0)** vale siempre 0 y descarta cualquier escritura.
9. **Codificación clásica de Patterson y Hennessy** para los opcodes y funct (por ejemplo, `addi = 001000`).

---

### 3. Campos de la instrucción

Sea `instruction[31:0]` la instrucción leída de la memoria de instrucciones.

| Campo         | Bits      | Ancho | Uso                                   |
| ------------- | --------- | ----- | ------------------------------------- |
| `opcode`      | `[31:26]` | 6     | Entrada de `control_unit`             |
| `rs`          | `[25:21]` | 5     | Registro fuente 1                     |
| `rt`          | `[20:16]` | 5     | Registro fuente 2 / destino en tipo I |
| `rd`          | `[15:11]` | 5     | Registro destino en tipo R            |
| `shamt`       | `[10:6]`  | 5     | No se usa (no hay desplazamientos)    |
| `funct`       | `[5:0]`   | 6     | Entrada de `alu_control`              |
| `imm16`       | `[15:0]`  | 16    | Entrada de `sign_ext`                 |
| `instr_index` | `[25:0]`  | 26    | Índice de la instrucción `j`          |

| Formato | Distribución                                    |
| ------- | ----------------------------------------------- |
| R       | `opcode(6) rs(5) rt(5) rd(5) shamt(5) funct(6)` |
| I       | `opcode(6) rs(5) rt(5) imm16(16)`               |
| J       | `opcode(6) instr_index(26)`                     |

---

### 4. Lista de módulos

#### 4.1 Resumen

| Módulo               | Archivo                    | Testbench               | Estado       |
| -------------------- | -------------------------- | ----------------------- | ------------ |
| `pc`                 | `src/pc.v`                 | `tb/tb_pc_imem.v`       | Implementado |
| `instruction_memory` | `src/instruction_memory.v` | `tb/tb_pc_imem.v`       | Implementado |
| `next_pc_logic`      | `src/next_pc_logic.v`      | `tb/tb_next_pc_logic.v` | Implementado |
| `register_file`      | `src/register_file.v`      | `tb/tb_register_file.v` | Implementado |
| `alu`                | `src/alu.v`                | `tb/tb_alu.v`           | Implementado |
| `alu_control`        | `src/alu_control.v`        | `tb/tb_alu_control.v`   | Implementado |
| `control_unit`       | `src/control_unit.v`       | `tb/tb_control_unit.v`  | Implementado |
| `data_memory`        | `src/data_memory.v`        | `tb/tb_data_memory.v`   | Implementado |
| `sign_ext`           | `src/sign_ext.v`           | `tb/tb_sign_ext.v`      | Implementado |
| `mux2`               | `src/mux2.v`               | `tb/tb_mux2.v`          | Implementado |
| `mips_top`           | `src/mips_top.v`           | `tb/tb_mips_top.v`      | Implementado |

Prueba en conjunto de `control_unit` + `data_memory`: `tb/tb_control_dmem.v`.
Prueba en conjunto de la ruta de la ALU (`control_unit` + `alu_control` + `alu`): `tb/tb_alu_path.v`.
Prueba en conjunto de la ruta de ejecución y escritura (todos los módulos menos PC, memoria de instrucciones y siguiente PC): `tb/tb_exec_path.v`.
Testbench base para las pruebas por instrucción: `tb/tb_base.v` (ejemplo de uso en `tb/tb_ejemplo_base.v`, sección 11).

#### 4.2 `pc` — Contador de programa

Registro de 32 bits. Se actualiza en el flanco de subida; con `reset = 1` vuelve a `0x00000000`. Valor inicial `0` en simulación.

| Puerto    | Dirección      | Ancho | Descripción                                |
| --------- | -------------- | ----- | ------------------------------------------ |
| `clk`     | entrada        | 1     | Reloj                                      |
| `reset`   | entrada        | 1     | Reset síncrono, activo en alto             |
| `next_pc` | entrada        | 32    | Siguiente PC ya seleccionado               |
| `pc_out`  | salida (`reg`) | 32    | Dirección de byte de la instrucción actual |

#### 4.3 `instruction_memory` — Memoria de instrucciones

Solo lectura, combinacional. Las posiciones no cubiertas por el archivo de precarga se rellenan con `0` (nop).

| Parámetro   | Valor por defecto   | Descripción         |
| ----------- | ------------------- | ------------------- |
| `ADDR_BITS` | `8`                 | 2^8 = 256 palabras  |
| `MEM_FILE`  | `"mem/program.hex"` | Archivo de precarga |

| Puerto        | Dirección | Ancho | Descripción                         |
| ------------- | --------- | ----- | ----------------------------------- |
| `addr`        | entrada   | 32    | PC (dirección de byte alineada a 4) |
| `instruction` | salida    | 32    | `mem[addr[ADDR_BITS+1:2]]`          |

#### 4.4 `next_pc_logic` — Lógica de siguiente PC

Combinacional. Calcula:

- Secuencial: `PC + 4`
- `beq`: `PC + 4 + (imm32 << 2)`, se toma cuando `Branch & Zero` (**Mux4**)
- `j`: `{PC+4[31:28], instr_index, 2'b00}` (**Mux5**)
- Si `Jump` y `Branch` llegan en 1 a la vez (la unidad de control no debería generarlo), `Jump` tiene prioridad.

| Puerto        | Dirección | Ancho | Descripción                                                                    |
| ------------- | --------- | ----- | ------------------------------------------------------------------------------ |
| `pc`          | entrada   | 32    | PC actual (no PC+4)                                                            |
| `instr_index` | entrada   | 26    | `instruction[25:0]`                                                            |
| `imm32`       | entrada   | 32    | Inmediato **ya extendido** por `sign_ext`. El `<< 2` se hace dentro del módulo |
| `Branch`      | entrada   | 1     | Señal de control                                                               |
| `Zero`        | entrada   | 1     | Bandera de la ALU                                                              |
| `Jump`        | entrada   | 1     | Señal de control                                                               |
| `pc_plus4`    | salida    | 32    | `pc + 4`                                                                       |
| `next_pc`     | salida    | 32    | Siguiente PC seleccionado                                                      |

#### 4.5 `register_file` — Banco de registros

32 registros de 32 bits. **Dos lecturas combinacionales** y **una escritura en flanco de subida**. El registro 0 vale siempre 0 y descarta escrituras. Equivalencia con las etiquetas del diagrama: `read_reg1` = AR1, `read_reg2` = AR2, `write_reg` = AW, `read_data1` = DR1, `read_data2` = DR2, `write_data` = DW.

Arreglo interno: `reg [31:0] regs [0:31]`. La línea 0 del archivo de precarga se ignora (`$zero` siempre 0). Si en un mismo ciclo se lee y se escribe un registro, la lectura entrega el valor anterior y el nuevo se guarda en el flanco.

| Parámetro   | Valor por defecto     | Descripción                                 |
| ----------- | --------------------- | ------------------------------------------- |
| `REGS_FILE` | `"mem/regs_init.hex"` | Estado inicial de los registros (32 líneas) |

| Puerto       | Dirección | Ancho | Descripción                         |
| ------------ | --------- | ----- | ----------------------------------- |
| `clk`        | entrada   | 1     | Reloj                               |
| `RegWrite`   | entrada   | 1     | Habilita la escritura               |
| `read_reg1`  | entrada   | 5     | Número del registro a leer 1 (`rs`) |
| `read_reg2`  | entrada   | 5     | Número del registro a leer 2 (`rt`) |
| `write_reg`  | entrada   | 5     | Número del registro destino         |
| `write_data` | entrada   | 32    | Dato a escribir                     |
| `read_data1` | salida    | 32    | Contenido del registro 1            |
| `read_data2` | salida    | 32    | Contenido del registro 2            |

#### 4.6 `alu` — Unidad aritmético-lógica

Combinacional. `slt` compara **con signo**.

| Puerto       | Dirección | Ancho | Descripción                   |
| ------------ | --------- | ----- | ----------------------------- |
| `alu_a`      | entrada   | 32    | Operando A (`read_data1`)     |
| `alu_b`      | entrada   | 32    | Operando B (salida de `Mux2`) |
| `ALUCtrl`    | entrada   | 3     | Operación (sección 6.2)       |
| `alu_result` | salida    | 32    | Resultado                     |
| `Zero`       | salida    | 1     | `1` si `alu_result == 0`      |

#### 4.7 `alu_control` — Control de la ALU

Combinacional.

| Puerto    | Dirección | Ancho | Descripción             |
| --------- | --------- | ----- | ----------------------- |
| `ALUOp`   | entrada   | 3     | Viene de `control_unit` |
| `funct`   | entrada   | 6     | `instruction[5:0]`      |
| `ALUCtrl` | salida    | 3     | Operación para la ALU   |

#### 4.8 `control_unit` — Unidad de control principal

Combinacional. Implementa la tabla de la sección 7.

| Puerto     | Dirección | Ancho | Descripción                                               |
| ---------- | --------- | ----- | --------------------------------------------------------- |
| `opcode`   | entrada   | 6     | `instruction[31:26]`                                      |
| `RegDst`   | salida    | 1     | Selecciona `rd` (1) o `rt` (0) como destino               |
| `ALUSrc`   | salida    | 1     | Selecciona `imm32` (1) o `read_data2` (0) como operando B |
| `MemtoReg` | salida    | 1     | Selecciona dato de memoria (1) o resultado de la ALU (0)  |
| `RegWrite` | salida    | 1     | Habilita escritura en el banco de registros               |
| `MemRead`  | salida    | 1     | Habilita lectura de la memoria de datos                   |
| `MemWrite` | salida    | 1     | Habilita escritura en la memoria de datos                 |
| `Branch`   | salida    | 1     | Indica `beq`                                              |
| `Jump`     | salida    | 1     | Indica `j`                                                |
| `ExtOp`    | salida    | 1     | 0 = extensión con signo, 1 = con ceros                    |
| `ALUOp`    | salida    | 3     | Tipo de operación (sección 6.1)                           |

#### 4.9 `data_memory` — Memoria de datos

Palabras de 32 bits. **Escritura en flanco de subida** cuando `MemWrite = 1`. **Lectura combinacional**: si `MemRead = 0`, `read_data` vale `0`.

Precarga: todas las posiciones arrancan en `0` y después se carga `MEM_FILE` con `$readmemh` (la línea N del archivo va a la palabra N, es decir, a la dirección de byte 4·N). Con `MEM_FILE = ""` no se carga ningún archivo. El testbench usa `mem/tests/dmem_tb.hex`.

| Parámetro   | Valor por defecto     | Descripción    |
| ----------- | --------------------- | -------------- |
| `ADDR_BITS` | `8`                   | 256 palabras   |
| `MEM_FILE`  | `"mem/dmem_init.hex"` | Estado inicial |

| Puerto       | Dirección | Ancho | Descripción                                    |
| ------------ | --------- | ----- | ---------------------------------------------- |
| `clk`        | entrada   | 1     | Reloj                                          |
| `MemRead`    | entrada   | 1     | Habilita lectura                               |
| `MemWrite`   | entrada   | 1     | Habilita escritura                             |
| `addr`       | entrada   | 32    | Dirección de byte (`alu_result`), alineada a 4 |
| `write_data` | entrada   | 32    | Dato a escribir (`read_data2`)                 |
| `read_data`  | salida    | 32    | Dato leído                                     |

#### 4.10 `sign_ext` — Extensor de inmediato

Combinacional. Nombre histórico del diagrama ("Sign Ext"); extiende con signo o con ceros según `ExtOp`.

| Puerto  | Dirección | Ancho | Descripción          |
| ------- | --------- | ----- | -------------------- |
| `imm16` | entrada   | 16    | `instruction[15:0]`  |
| `ExtOp` | entrada   | 1     | 0 = signo, 1 = ceros |
| `imm32` | salida    | 32    | Inmediato extendido  |

#### 4.11 `mux2` — Multiplexor 2 a 1 genérico

Se instancia para `Mux1`, `Mux2` y `Mux3`.

| Parámetro | Valor por defecto | Descripción   |
| --------- | ----------------- | ------------- |
| `WIDTH`   | `32`              | Ancho del bus |

| Puerto | Dirección | Ancho   | Descripción            |
| ------ | --------- | ------- | ---------------------- |
| `in0`  | entrada   | `WIDTH` | Se elige con `sel = 0` |
| `in1`  | entrada   | `WIDTH` | Se elige con `sel = 1` |
| `sel`  | entrada   | 1       | Selector               |
| `out`  | salida    | `WIDTH` | Salida                 |

#### 4.12 `mips_top` — Top-level

Conecta todos los módulos (issue #12).

| Parámetro   | Valor por defecto     | Descripción                           |
| ----------- | --------------------- | ------------------------------------- |
| `IMEM_FILE` | `"mem/program.hex"`   | Programa a ejecutar                   |
| `DMEM_FILE` | `"mem/dmem_init.hex"` | Estado inicial de la memoria de datos |
| `REGS_FILE` | `"mem/regs_init.hex"` | Estado inicial de los registros       |

| Puerto  | Dirección | Ancho | Descripción                    |
| ------- | --------- | ----- | ------------------------------ |
| `clk`   | entrada   | 1     | Reloj                          |
| `reset` | entrada   | 1     | Reset síncrono, activo en alto |

Los testbenches observan las señales internas de la sección 8 por jerarquía (por ejemplo `dut.alu_result`) y con las formas de onda.

**Nombres de instancia** (para leer el estado por jerarquía, por ejemplo `dut.u_regfile.regs[8]` o `dut.u_dmem.mem[1]`):

| Instancia       | Módulo               | Arreglo interno o nota |
| --------------- | -------------------- | ---------------------- |
| `u_pc`          | `pc`                 |                        |
| `u_imem`        | `instruction_memory` | `mem`                  |
| `u_control`     | `control_unit`       |                        |
| `u_mux1`        | `mux2 #(5)`          | `RegDst`               |
| `u_regfile`     | `register_file`      | `regs`                 |
| `u_sign_ext`    | `sign_ext`           |                        |
| `u_mux2`        | `mux2 #(32)`         | `ALUSrc`               |
| `u_alu_control` | `alu_control`        |                        |
| `u_alu`         | `alu`                |                        |
| `u_dmem`        | `data_memory`        | `mem`                  |
| `u_mux3`        | `mux2 #(32)`         | `MemtoReg`             |
| `u_next_pc`     | `next_pc_logic`      | `Mux4` y `Mux5`        |

El testbench base (sección 11) solo depende de `u_regfile.regs`, `u_dmem.mem`, `u_imem.mem`, de las señales `pc_out` e `instruction` y de las señales de control con los nombres de la sección 8. Si alguno cambia, se ajusta en el bloque de `` `define `` al inicio de `tb/tb_base.v`.

---

### 5. Multiplexores

| Mux    | Controlado por  | Ancho | `in0` (sel = 0)  | `in1` (sel = 1)  | Salida                       |
| ------ | --------------- | ----- | ---------------- | ---------------- | ---------------------------- |
| `Mux1` | `RegDst`        | 5     | `rt`             | `rd`             | `write_reg`                  |
| `Mux2` | `ALUSrc`        | 32    | `read_data2`     | `imm32`          | `alu_b`                      |
| `Mux3` | `MemtoReg`      | 32    | `alu_result`     | `mem_read_data`  | `write_data`                 |
| `Mux4` | `Branch & Zero` | 32    | `pc_plus4`       | destino de `beq` | (interno de `next_pc_logic`) |
| `Mux5` | `Jump`          | 32    | salida de `Mux4` | destino de `j`   | `next_pc`                    |

`Mux1`, `Mux2` y `Mux3` son instancias de `mux2`. `Mux4` y `Mux5` están descritos dentro de `next_pc_logic`.

---

### 6. Codificaciones

#### 6.1 `ALUOp` (3 bits, `control_unit` → `alu_control`)

| `ALUOp` | Instrucciones | Operación     |
| ------- | ------------- | ------------- |
| `000`   | lw, sw, addi  | add           |
| `001`   | beq           | sub           |
| `010`   | tipo R        | según `funct` |
| `011`   | andi          | and           |
| `100`   | ori           | or            |
| `101`   | slti          | slt           |

#### 6.2 `ALUCtrl` (3 bits, `alu_control` → `alu`)

| `ALUCtrl` | Operación       |
| --------- | --------------- |
| `000`     | and             |
| `001`     | or              |
| `010`     | add             |
| `110`     | sub             |
| `111`     | slt (con signo) |

#### 6.3 `funct` de las instrucciones tipo R

| Instrucción | `funct`  | `ALUCtrl` resultante |
| ----------- | -------- | -------------------- |
| add         | `100000` | `010`                |
| sub         | `100010` | `110`                |
| and         | `100100` | `000`                |
| or          | `100101` | `001`                |
| slt         | `101010` | `111`                |

Para `ALUOp = 010` con un `funct` no soportado, `ALUCtrl` queda en `3'bxxx` para detectar el error en simulación.

---

### 7. Tabla de control (opcode → señales)

`x` significa "no importa". En `src/control_unit.v` **todas las `x` se implementan como 0** (para j, `ALUOp = 000`), para que no aparezcan valores X en las formas de onda. Un opcode no soportado pone todas las señales en 0: no escribe registros ni memoria y no salta.

| Instrucción                     | `opcode` | RegDst | ALUSrc | MemtoReg | RegWrite | MemRead | MemWrite | Branch | Jump | ExtOp | ALUOp |
| ------------------------------- | -------- | ------ | ------ | -------- | -------- | ------- | -------- | ------ | ---- | ----- | ----- |
| tipo R (add, sub, slt, or, and) | `000000` | 1      | 0      | 0        | 1        | 0       | 0        | 0      | 0    | x     | `010` |
| addi                            | `001000` | 0      | 1      | 0        | 1        | 0       | 0        | 0      | 0    | 0     | `000` |
| slti                            | `001010` | 0      | 1      | 0        | 1        | 0       | 0        | 0      | 0    | 0     | `101` |
| andi                            | `001100` | 0      | 1      | 0        | 1        | 0       | 0        | 0      | 0    | 1     | `011` |
| ori                             | `001101` | 0      | 1      | 0        | 1        | 0       | 0        | 0      | 0    | 1     | `100` |
| lw                              | `100011` | 0      | 1      | 1        | 1        | 1       | 0        | 0      | 0    | 0     | `000` |
| sw                              | `101011` | x      | 1      | x        | 0        | 0       | 1        | 0      | 0    | 0     | `000` |
| beq                             | `000100` | x      | 0      | x        | 0        | 0       | 0        | 1      | 0    | 0     | `001` |
| j                               | `000010` | x      | x      | x        | 0        | 0       | 0        | 0      | 1    | x     | `xxx` |

---

### 8. Señales internas del top

Nombres fijos para cablear `mips_top` y para las formas de onda.

| Señal           | Ancho | Origen                  | Destino                                       |
| --------------- | ----- | ----------------------- | --------------------------------------------- |
| `pc_out`        | 32    | `pc`                    | `instruction_memory.addr`, `next_pc_logic.pc` |
| `instruction`   | 32    | `instruction_memory`    | campos de la sección 3                        |
| `pc_plus4`      | 32    | `next_pc_logic`         | observación                                   |
| `next_pc`       | 32    | `next_pc_logic`         | `pc.next_pc`                                  |
| `opcode`        | 6     | `instruction[31:26]`    | `control_unit`                                |
| `rs`            | 5     | `instruction[25:21]`    | `register_file.read_reg1`                     |
| `rt`            | 5     | `instruction[20:16]`    | `register_file.read_reg2`, `Mux1.in0`         |
| `rd`            | 5     | `instruction[15:11]`    | `Mux1.in1`                                    |
| `funct`         | 6     | `instruction[5:0]`      | `alu_control`                                 |
| `imm16`         | 16    | `instruction[15:0]`     | `sign_ext`                                    |
| `instr_index`   | 26    | `instruction[25:0]`     | `next_pc_logic`                               |
| `imm32`         | 32    | `sign_ext`              | `Mux2.in1`, `next_pc_logic.imm32`             |
| `write_reg`     | 5     | `Mux1`                  | `register_file.write_reg`                     |
| `read_data1`    | 32    | `register_file`         | `alu.alu_a`                                   |
| `read_data2`    | 32    | `register_file`         | `Mux2.in0`, `data_memory.write_data`          |
| `alu_b`         | 32    | `Mux2`                  | `alu.alu_b`                                   |
| `ALUCtrl`       | 3     | `alu_control`           | `alu`                                         |
| `alu_result`    | 32    | `alu`                   | `data_memory.addr`, `Mux3.in0`                |
| `Zero`          | 1     | `alu`                   | `next_pc_logic`                               |
| `mem_read_data` | 32    | `data_memory.read_data` | `Mux3.in1`                                    |
| `write_data`    | 32    | `Mux3`                  | `register_file.write_data`                    |

Las señales de control (`RegDst`, `ALUSrc`, `MemtoReg`, `RegWrite`, `MemRead`, `MemWrite`, `Branch`, `Jump`, `ExtOp`, `ALUOp`) salen de `control_unit` con esos mismos nombres.

---

### 9. Estructura de archivos

```
MIPS/
├── README.md
├── src/        código fuente (un módulo por archivo)
├── tb/         testbenches
├── mem/        archivos .hex de precarga (program.hex, regs_init.hex, dmem_init.hex, tests/)
├── docs/       este contrato, tabla de validación y reporte web
└── scripts/    utilidades (opcional)
```

---

### 10. Pendientes por confirmar

- [ ] Numeración de `Mux1` a `Mux3` frente a la Figura 1 del curso (aquí se asignó en el orden de Patterson y Hennessy: `RegDst`, `ALUSrc`, `MemtoReg`).
- [x] Nombres de puertos de `register_file`: los de la sección 4.5 (implementado en el issue #6).
- [x] Comportamiento de `ALUCtrl` ante un `funct` no soportado: `3'bxxx` (implementado en `alu_control`; la ALU también responde `xxx` ante un código no válido).
- [x] Puertos del `mips_top`: solo `clk` y `reset` (implementado en el issue #12).
- [ ] Nombre del extensor: `sign_ext` (nombre del diagrama) frente a uno más descriptivo como `imm_ext`.

---

### 11. Testbench base (`tb/tb_base.v`)

Plantilla para todas las pruebas por instrucción, para que sean reproducibles y se vean iguales. Cada prueba instancia `tb_base` con sus archivos de estado inicial y llama a sus tareas:

| Tarea                         | Qué hace                                                                                       |
| ----------------------------- | ---------------------------------------------------------------------------------------------- |
| `start`                       | Abre el `.vcd`, aplica el reset y carga el estado inicial. Queda PC = 0 con la instrucción 0 en curso. |
| `step(n)`                     | Ejecuta `n` instrucciones (n flancos de subida).                                               |
| `step_until_pc(dir, max)`     | Ejecuta hasta que el PC valga `dir`; falla si no llega en `max` instrucciones.                |
| `check_pc(esperado)`          | Compara el PC.                                                                                 |
| `check_reg(n, esperado)`      | Compara el registro `n`.                                                                       |
| `check_mem(dir, esperado)`    | Compara la palabra en la dirección de byte `dir` (alineada a 4).                               |
| `check_ctrl(esperado)`        | Compara las 12 señales de control de la instrucción en curso (orden de la sección 7).         |
| `check_ctrl_of("lw")`         | Igual, con los valores de la tabla de la sección 7 para esa instrucción.                       |
| `check_value(etq, obt, esp)`  | Compara cualquier otro valor de 32 bits (por ejemplo `tb.dut.alu_result`).                     |
| `section("...")`              | Imprime un título para separar casos.                                                          |
| `show_state`                  | Imprime el PC, la instrucción y los registros distintos de 0.                                  |
| `finish`                      | Imprime el resumen (`RESULTADO: ...`) y termina.                                               |

- **Estado inicial:** parámetros `IMEM_FILE`, `REGS_FILE` y `DMEM_FILE`. Después del reset, el testbench pone todo en 0 y vuelve a leer los tres archivos, para que una instrucción que escriba durante el ciclo de reset no altere el estado de la prueba. Por convención: `mem/tests/<caso>.hex` (programa), `mem/tests/<caso>_regs.hex` y `mem/tests/<caso>_dmem.hex`; si una prueba no necesita estado propio, usa `mem/regs_init.hex` y `mem/dmem_init.hex` (todo en 0).
- **Formas de onda:** `TEST_NAME` debe ser el nombre del archivo del testbench (por ejemplo `"tb_add"`), así el `.vcd` termina en `build/tb_add.vcd` y `--wave` / `-Wave` lo encuentra.
- **Registro en los scripts:** `"add|tb/tb_add.v|$TOP_SRCS"` en `run_all.sh` y `@{ Name = "add"; Tb = "tb/tb_add.v"; Src = $TopSrcs }` en `run_all.ps1`.
