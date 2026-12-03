# sim/slt.do
# Pruebas de slt y escritura en $zero (issue #19) en ModelSim.
#
# Uso: en la ventana Transcript de ModelSim, parado en la raiz del repo:
#   cd C:/Users/<usuario>/Documents/ARQ_CUCEI/mips
#   do sim/slt.do
#
# Compila src/ y el testbench, corre tb_slt hasta el final, agrega las senales
# de la captura y encuadra 10ns a 85ns. El resultado PASS/FAIL sale en el Transcript.

# Si ya habia una simulacion cargada, se cierra para empezar de cero
if {[runStatus] != "nodesign"} { quit -sim }

vlib work
# -timescale: los modulos de src/ no traen `timescale y los testbench si (1ns/1ps)
vlog -timescale 1ns/1ps \
    src/alu.v src/alu_control.v src/control_unit.v src/data_memory.v \
    src/instruction_memory.v src/mips_top.v src/mux2.v src/next_pc_logic.v \
    src/pc.v src/register_file.v src/sign_ext.v tb/tb_base.v \
    tb/tb_slt.v

# +acc deja ver las senales internas; -onfinish stop evita que $finish cierre ModelSim
vsim -voptargs=+acc -onfinish stop work.tb_slt

add wave -divider "Busqueda"
add wave -label clk                              /tb_slt/tb/clk
add wave -label pc_out        -radix hexadecimal /tb_slt/tb/dut/pc_out
add wave -label instruction   -radix hexadecimal /tb_slt/tb/dut/instruction
add wave -divider "Control"
add wave -label RegWrite                         /tb_slt/tb/dut/RegWrite
add wave -label ALUCtrl       -radix binary      /tb_slt/tb/dut/ALUCtrl
add wave -divider "Datos"
add wave -label read_data1    -radix decimal     /tb_slt/tb/dut/read_data1
add wave -label alu_b         -radix decimal     /tb_slt/tb/dut/alu_b
add wave -label alu_result    -radix decimal     /tb_slt/tb/dut/alu_result
add wave -label write_reg     -radix unsigned    /tb_slt/tb/dut/write_reg
add wave -divider "Registros"
add wave -label {$t2}         -radix decimal     /tb_slt/t2
add wave -label {$t3}         -radix decimal     /tb_slt/t3
add wave -label {$t4}         -radix decimal     /tb_slt/t4
add wave -label {$t5}         -radix decimal     /tb_slt/t5
add wave -label {$zero}       -radix decimal     /tb_slt/zero
add wave -label {$s0}         -radix decimal     /tb_slt/s0

run -all
wave zoom range 10ns 85ns
