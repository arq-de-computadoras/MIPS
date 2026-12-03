# sim/j.do
# Prueba de j (issue #20) en ModelSim.
#
# Uso: en la ventana Transcript de ModelSim, parado en la raiz del repo:
#   cd C:/Users/<usuario>/Documents/ARQ_CUCEI/mips
#   do sim/j.do
#
# Compila src/ y el testbench, corre tb_j hasta el final, agrega las senales
# de la captura y encuadra 10ns a 85ns. El resultado PASS/FAIL sale en el Transcript.

# Si ya habia una simulacion cargada, se cierra para empezar de cero
if {[runStatus] != "nodesign"} { quit -sim }

vlib work
# -timescale: los modulos de src/ no traen `timescale y los testbench si (1ns/1ps)
vlog -timescale 1ns/1ps \
    src/alu.v src/alu_control.v src/control_unit.v src/data_memory.v \
    src/instruction_memory.v src/mips_top.v src/mux2.v src/next_pc_logic.v \
    src/pc.v src/register_file.v src/sign_ext.v tb/tb_base.v \
    tb/tb_j.v

# +acc deja ver las senales internas; -onfinish stop evita que $finish cierre ModelSim
vsim -voptargs=+acc -onfinish stop work.tb_j

add wave -divider "Busqueda"
add wave -label clk                              /tb_j/tb/clk
add wave -label pc_out        -radix hexadecimal /tb_j/tb/dut/pc_out
add wave -label instruction   -radix hexadecimal /tb_j/tb/dut/instruction
add wave -divider "Control"
add wave -label Jump                             /tb_j/tb/dut/Jump
add wave -label RegWrite                         /tb_j/tb/dut/RegWrite
add wave -label MemWrite                         /tb_j/tb/dut/MemWrite
add wave -divider "Siguiente PC"
add wave -label pc_plus4      -radix hexadecimal /tb_j/tb/dut/pc_plus4
add wave -label next_pc       -radix hexadecimal /tb_j/tb/dut/next_pc
add wave -divider "Registros y memoria"
add wave -label {$t0}         -radix decimal     /tb_j/t0
add wave -label {$t1}         -radix decimal     /tb_j/t1
add wave -label {$t2}         -radix decimal     /tb_j/t2
add wave -label {Mem[0x00]}   -radix hexadecimal /tb_j/mem0

run -all
wave zoom range 10ns 85ns
