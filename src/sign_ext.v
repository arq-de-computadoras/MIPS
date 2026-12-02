// sign_ext.v
// Extensor de inmediato de 16 a 32 bits del datapath monociclo MIPS (issue #7).
// Combinacional. Se llama sign_ext por el bloque "Sign Ext" del diagrama de clase,
// pero extiende con signo o con ceros según ExtOp (sale de control_unit):
//
//   ExtOp = 0  con signo: copia el bit 15 en los 16 bits altos.
//              addi, slti, lw, sw y beq.   0xFFFB -> 0xFFFFFFFB (sigue valiendo -5)
//   ExtOp = 1  con ceros: los 16 bits altos valen 0.
//              andi y ori.                 0xFFFB -> 0x0000FFFB
//
// Con un inmediato positivo (bit 15 = 0) las dos extensiones dan lo mismo.

module sign_ext (
    input  wire [15:0] imm16,  // instruction[15:0]
    input  wire        ExtOp,  // 0 = con signo, 1 = con ceros
    output wire [31:0] imm32   // inmediato extendido
);

    assign imm32 = ExtOp ? {16'h0000, imm16}              // con ceros
                         : {{16{imm16[15]}}, imm16};      // con signo

endmodule
