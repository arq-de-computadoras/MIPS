// mux2.v
// Multiplexor 2 a 1 genérico del datapath monociclo MIPS (issue #7). Combinacional.
// El parámetro WIDTH fija el ancho; se instancia tres veces en mips_top
// (docs/Interfaces.md, sección 5):
//
//   Mux1  WIDTH = 5   sel = RegDst    in0 = rt          in1 = rd             out = write_reg
//   Mux2  WIDTH = 32  sel = ALUSrc    in0 = read_data2  in1 = imm32          out = alu_b
//   Mux3  WIDTH = 32  sel = MemtoReg  in0 = alu_result  in1 = mem_read_data  out = write_data
//
// Mux4 y Mux5 (siguiente PC) están dentro de next_pc_logic.

module mux2 #(
    parameter WIDTH = 32
) (
    input  wire [WIDTH-1:0] in0,  // sale con sel = 0
    input  wire [WIDTH-1:0] in1,  // sale con sel = 1
    input  wire             sel,  // selector (señal de control)
    output wire [WIDTH-1:0] out
);

    assign out = sel ? in1 : in0;

endmodule
