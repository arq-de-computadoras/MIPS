# sim/humo.do
# Prueba de humo (issue #16) en ModelSim.
#
# Uso: en la ventana Transcript de ModelSim, parado en la raiz del repo:
#   cd C:/Users/<usuario>/Documents/ARQ_CUCEI/mips
#   do sim/humo.do
#
# Compila src/ y el testbench, corre tb_humo hasta el final, agrega las senales
# de la captura y encuadra 10ns a 105ns. El resultado PASS/FAIL sale en el Transcript.
# Para la captura de la salida del ciclo:  wave zoom range 395ns 495ns

# Si ya habia una simulacion cargada, se cierra para empezar de cero
if {[runStatus] != "nodesign"} { quit -sim }

vlib work
# -timescale: los modulos de src/ no traen `timescale y los testbench si (1ns/1ps)
vlog -timescale 1ns/1ps \
    src/alu.v src/alu_control.v src/control_unit.v src/data_memory.v \
    src/instruction_memory.v src/mips_top.v src/mux2.v src/next_pc_logic.v \
    src/pc.v src/register_file.v src/sign_ext.v tb/tb_base.v \
    tb/tb_humo.v

# +acc deja ver las senales internas; -onfinish stop evita que $finish cierre ModelSim
vsim -voptargs=+acc -onfinish stop work.tb_humo

add wave -divider "Busqueda"
add wave -label clk                            /tb_humo/tb/clk
add wave -label pc_out      -radix hexadecimal /tb_humo/tb/dut/pc_out
add wave -label instruction -radix hexadecimal /tb_humo/tb/dut/instruction
add wave -divider "Control"
add wave -label RegWrite                       /tb_humo/tb/dut/RegWrite
add wave -label Branch                         /tb_humo/tb/dut/Branch
add wave -label Jump                           /tb_humo/tb/dut/Jump
add wave -label MemWrite                       /tb_humo/tb/dut/MemWrite
add wave -label MemtoReg                       /tb_humo/tb/dut/MemtoReg
add wave -divider "Datos"
add wave -label alu_result  -radix decimal     /tb_humo/tb/dut/alu_result
add wave -label Zero                           /tb_humo/tb/dut/Zero
add wave -label next_pc     -radix hexadecimal /tb_humo/tb/dut/next_pc
add wave -divider "Registros"
add wave -label {$t0}         -radix decimal     /tb_humo/t0
add wave -label {$t1}         -radix decimal     /tb_humo/t1
add wave -label {$t2}         -radix decimal     /tb_humo/t2
add wave -label {$t3}         -radix decimal     /tb_humo/t3

run -all
wave zoom range 10ns 105ns
