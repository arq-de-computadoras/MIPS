MIPS/
├── README.md                  # herramienta, versión, dependencias y pasos para reproducir
├── .gitignore                 # *.vvp, *.vcd, etc.
├── Makefile                   # (opcional) o scripts/run_all.sh: compila y corre todos los tb
│
├── src/                       # código fuente del datapath
│   ├── pc.v
│   ├── instruction_memory.v
│   ├── next_pc_logic.v
│   ├── register_file.v
│   ├── alu.v
│   ├── alu_control.v
│   ├── control_unit.v
│   ├── data_memory.v
│   ├── sign_ext.v             # extensor con ExtOp
│   ├── mux2.v                 # multiplexor genérico (Mux1…Mux5)
│   └── mips_top.v             # top-level (issue #12)
│
├── tb/                        # testbenches
│   ├── tb_pc_imem.v
│   ├── tb_next_pc_logic.v
│   ├── tb_register_file.v
│   ├── tb_alu.v
│   ├── tb_control_unit.v
│   └── tb_mips_top.v          # pruebas de las 13 instrucciones y casos adicionales
│
├── mem/                       # archivos de precarga (.hex)
│   ├── program.hex            # prueba PC + memoria de instrucciones
│   ├── regs_init.hex          # estado inicial de registros
│   ├── dmem_init.hex          # estado inicial de memoria de datos
│   └── tests/                 # un programa por instrucción o caso
│       ├── add.hex
│       ├── beq_taken.hex
│       └── ...
│
├── docs/                      # documentación y reporte web (GitHub Pages: rama main, carpeta /docs)
│   ├── interfaces.md          # contrato: módulos, puertos, anchos, tabla de control (issue #2)
│   ├── validation_table.md    # tabla de validación de las 13 instrucciones y casos extra
│   ├── index.html             # reporte técnico publicado
│   ├── assets/
│   │   ├── datapath.svg       # diagrama propio con módulos, anchos y controles
│   │   └── waveforms/         # capturas de GTKWave
│   └── ia_declaration.md      # declaración de uso de IA
│
└── scripts/                   # (opcional) utilidades, p. ej. ensamblador a .hex