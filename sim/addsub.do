# sim/addsub.do
# Pruebas de add y sub (issue #17) en ModelSim.
#
# Uso: en la ventana Transcript de ModelSim, parado en la raiz del repo:
#   cd C:/Users/<usuario>/Documents/ARQ_CUCEI/mips
#   do sim/addsub.do
#
# Compila src/ y el testbench, corre tb_addsub hasta el final, agrega las senales
# de la captura y encuadra 10ns a 75ns. El resultado PASS/FAIL sale en el Transcript.

# Si ya habia una simulacion cargada, se cierra para empezar de cero
if {[runStatus] != "nodesign"} { quit -sim }

vlib work
# -timescale: los modulos de src/ no traen `timescale y los testbench si (1ns/1ps)
vlog -timescale 1ns/1ps \
    src/alu.v src/alu_control.v src/control_unit.v src/data_memory.v \
    src/instruction_memory.v src/mips_top.v src/mux2.v src/next_pc_logic.v \
    src/pc.v src/register_file.v src/sign_ext.v tb/tb_base.v \
    tb/tb_addsub.v

# +acc deja ver las senales internas; -onfinish stop evita que $finish cierre ModelSim
vsim -voptargs=+acc -onfinish stop work.tb_addsub

add wave -divider "Busqueda"
add wave -label clk                            /tb_addsub/tb/clk
add wave -label pc_out      -radix hexadecimal /tb_addsub/tb/dut/pc_out
add wave -label instruction -radix hexadecimal /tb_addsub/tb/dut/instruction
add wave -divider "Control"
add wave -label RegDst                         /tb_addsub/tb/dut/RegDst
add wave -label RegWrite                       /tb_addsub/tb/dut/RegWrite
add wave -label ALUOp       -radix binary      /tb_addsub/tb/dut/ALUOp
add wave -label ALUCtrl     -radix binary      /tb_addsub/tb/dut/ALUCtrl
add wave -divider "Datos"
add wave -label read_data1  -radix decimal     /tb_addsub/tb/dut/read_data1
add wave -label alu_b       -radix decimal     /tb_addsub/tb/dut/alu_b
add wave -label alu_result  -radix decimal     /tb_addsub/tb/dut/alu_result
add wave -label write_reg   -radix unsigned    /tb_addsub/tb/dut/write_reg
add wave -divider "Registros"
add wave -label {$t3}         -radix decimal     /tb_addsub/t3
add wave -label {$t4}         -radix decimal     /tb_addsub/t4
add wave -label {$t5}         -radix decimal     /tb_addsub/t5
add wave -label {$t6}         -radix decimal     /tb_addsub/t6

run -all
wave zoom range 10ns 75ns
