# Datapath monociclo MIPS de 32 bits

Proyecto final de Arquitectura de Computadoras (CUCEI). Procesador MIPS monociclo en Verilog que ejecuta 13 instrucciones: `add`, `sub`, `and`, `or`, `slt`, `addi`, `slti`, `andi`, `ori`, `lw`, `sw`, `beq` y `j`.

**Reporte técnico web:** https://arq-de-computadoras.github.io/MIPS/

## Herramientas y versiones

El proyecto se simula con cualquiera de estas dos opciones. Las dos ejecutan los mismos testbenches.

| Herramienta | Versión | Para qué |
|---|---|---|
| ModelSim-FPGAs Standard Edition | 20.1.1 | Compilar, simular y ver formas de onda con los scripts `.do` de `sim/` |
| Icarus Verilog | 13.0 | Compilar y simular con `scripts/run_all.sh` o `scripts/run_all.ps1` |
| GTKWave Analyzer | v3.3.128 | Ver las formas de onda (`.vcd`) que genera Icarus Verilog |
| Node.js | 22 | Solo para compilar el reporte web en local (opcional) |

## Dependencias e instalación

**Icarus Verilog y GTKWave**

| Sistema | Instalación |
|---|---|
| CachyOS / Arch Linux | `sudo pacman -S iverilog gtkwave` |
| Ubuntu / Debian | `sudo apt install iverilog gtkwave` |
| Windows | Instalador de Icarus Verilog (incluye GTKWave): https://bleyer.org/icarus/. Marcar "Add executable folder(s) to the user PATH". |

Para comprobar la instalación: `iverilog -V` y `gtkwave --version`.

**ModelSim:** ModelSim-FPGAs Standard Edition 20.1.1, del instalador de Intel FPGA.

**Reporte web (opcional):** Node.js 22 con npm.

## Estructura de carpetas

```
MIPS/
├── README.md
├── src/                    Código fuente del datapath (Verilog)
│   ├── mips_top.v          Módulo principal: conecta todo el datapath
│   ├── pc.v                Contador de programa
│   ├── instruction_memory.v
│   ├── next_pc_logic.v     PC + 4, destino de beq y de j
│   ├── register_file.v     Banco de 32 registros
│   ├── control_unit.v      Señales de control a partir del opcode
│   ├── alu_control.v       Operación de la ALU a partir de ALUOp y funct
│   ├── alu.v
│   ├── sign_ext.v          Extensor de inmediato (con signo o con ceros, según ExtOp)
│   ├── mux2.v              Multiplexor genérico de 2 entradas
│   └── data_memory.v
├── tb/                     Testbenches
│   ├── tb_base.v           Testbench base: reloj, reset, carga de memorias y revisiones
│   ├── tb_<módulo>.v       Pruebas de cada módulo por separado
│   └── tb_<instrucción>.v  Pruebas por instrucción sobre el procesador completo
├── mem/                    Archivos de precarga (.hex)
│   ├── program.hex, regs_init.hex, dmem_init.hex
│   └── tests/              Programa, registros y memoria iniciales de cada prueba
├── sim/                    Scripts de ModelSim (.do), uno por prueba
├── scripts/
│   ├── run_all.sh          Compila y corre los testbenches con Icarus Verilog (Linux)
│   ├── run_all.ps1         Lo mismo en Windows (PowerShell)
│   └── tabla_validacion.mjs  Genera docs/Tabla de validacion.md
├── docs/
│   ├── Proyecto final - Arquitectura de Computadoras - Informatica.pdf   Enunciado
│   ├── Interfaces.md       Módulos, puertos, anchos y tabla de control
│   ├── Tabla de validacion.md
│   ├── Formas de onda.md   Cómo generar y leer las formas de onda
│   └── assets/             Diagrama del datapath y capturas (waveforms/)
├── web/                    Código del reporte web (React + Vite)
└── .github/workflows/      Publicación del reporte en GitHub Pages
```

`build/` se crea al simular (ejecutables y `.vcd`) y no se sube al repositorio.

## Correr los testbenches

Todo se corre desde la **raíz del repositorio**, porque los archivos `.hex` se cargan con rutas relativas a ella.

### Con Icarus Verilog

**Linux**
```bash
./scripts/run_all.sh                 # todos los testbenches
./scripts/run_all.sh --list          # lista de testbenches registrados
./scripts/run_all.sh beq             # uno solo
./scripts/run_all.sh beq --wave      # uno solo y abre sus formas de onda en GTKWave
```

**Windows (PowerShell)**
```powershell
.\scripts\run_all.ps1
.\scripts\run_all.ps1 -List
.\scripts\run_all.ps1 beq
.\scripts\run_all.ps1 beq -Wave
```

Cada testbench imprime sus revisiones (PASS/FAIL). Los que usan el testbench base terminan con `RESULTADO: TODAS LAS PRUEBAS PASARON (n/n)` o con el número de fallos. Al final aparece el resumen (`Resumen: 23 OK, 0 con fallos, 0 omitidos`). El script devuelve 0 si todo pasó y 1 si algo falló.

| Nombre | Qué prueba |
|---|---|
| `pc_imem`, `next_pc_logic`, `control_unit`, `data_memory`, `control_dmem`, `alu`, `alu_control`, `alu_path`, `register_file`, `sign_ext`, `mux2`, `exec_path` | Cada módulo, o un grupo pequeño de módulos, por separado |
| `mips_top` | Conexiones del procesador completo |
| `ejemplo_base` | Ejemplo de uso del testbench base |
| `humo` | Prueba de humo: un programa con ciclo, sw y lw |
| `addsub`, `andor`, `slt`, `j` | add/sub, and/or, slt y escritura en $zero, j |
| `addi_slti`, `andi_ori`, `lw_sw`, `beq` | addi/slti, andi/ori, lw/sw, beq |

### Con ModelSim

En la ventana **Transcript**, primero moverse a la raíz del repositorio:
```tcl
cd C:/ruta/al/repo/MIPS
```

Las pruebas con script en `sim/` (`humo`, `addsub`, `andor`, `slt` y `j`) se corren con:
```tcl
do sim/addsub.do
```
El script compila, simula, agrega las señales a la ventana de ondas y encuadra la vista. Los PASS/FAIL salen en el Transcript.

Para cualquier otro testbench (por ejemplo `tb_beq`):
```tcl
vlib work
vlog -timescale 1ns/1ps src/*.v tb/tb_base.v tb/tb_beq.v
vsim -voptargs=+acc -onfinish stop work.tb_beq
add wave -r /tb_beq/tb/dut/*
run -all
```
`add wave -r /tb_<nombre>/tb/dut/*` agrega todas las señales del procesador en las pruebas que usan el testbench base. En las de un solo módulo, las señales se agregan desde la ventana Objects.

## Ver las formas de onda

- **GTKWave:** `./scripts/run_all.sh <nombre> --wave` simula y abre GTKWave con `build/tb_<nombre>.vcd`. Las señales se agregan desde el panel SST (`tb_<nombre> → tb → dut`) con **Append**. Con **Time → Zoom → Zoom Best Fit** se ve toda la simulación.
- **ModelSim:** la ventana Wave se abre sola con `do sim/<prueba>.do` o con `add wave`.

En `docs/Formas de onda.md` está cómo leerlas. Las capturas con su explicación están en el reporte web, en la sección "Pruebas y evidencias".

## Reporte web

Publicado en https://arq-de-computadoras.github.io/MIPS/. Se vuelve a publicar solo, con GitHub Actions, en cada push a `main`.

Para compilarlo y verlo en local:
```bash
cd web
npm install
npm run dev        # servidor de desarrollo; abrir la dirección que muestra
npm run build      # versión final en web/dist/
```

La tabla de validación del reporte sale de `web/src/data/pruebas.js`. Después de editarla, `node scripts/tabla_validacion.mjs` regenera `docs/Tabla de validacion.md`.
