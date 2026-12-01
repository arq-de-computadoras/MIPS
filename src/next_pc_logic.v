// next_pc_logic.v
// Lógica de selección del siguiente PC del datapath monociclo MIPS de 32 bits.
// Módulo combinacional (sin reloj). Sin ranura de retardo: el salto es inmediato.
//
//   Secuencial : PC + 4
//   beq        : PC + 4 + (imm32 << 2), se toma cuando Branch & Zero   (Mux4)
//   j          : {PC+4[31:28], instr[25:0], 2'b00}                     (Mux5)
//
// Prioridad: si Jump y Branch llegaran en 1 a la vez (la unidad de control
// no debería generarlo), Jump tiene prioridad.

module next_pc_logic (
    input  wire [31:0] pc,           // PC actual (dirección de byte, alineada a 4)
    input  wire [25:0] instr_index,  // instr[25:0], índice de 26 bits de la instrucción j
    input  wire [31:0] imm32,        // inmediato ya extendido con signo (sale de Sign Ext)
    input  wire        Branch,       // señal Branch de la unidad de control
    input  wire        Zero,         // bandera Zero de la ALU
    input  wire        Jump,         // señal Jump de la unidad de control
    output wire [31:0] pc_plus4,     // PC + 4 (también útil para formas de onda)
    output wire [31:0] next_pc       // siguiente PC seleccionado
);

    wire [31:0] branch_target;   // destino de beq
    wire [31:0] jump_target;     // destino de j
    wire [31:0] mux4_out;        // salida de Mux4: PC+4 o destino de beq
    wire        take_branch;     // Branch & Zero

    // Avance secuencial
    assign pc_plus4 = pc + 32'd4;

    // Destino de beq: PC + 4 + (imm32 << 2)
    assign branch_target = pc_plus4 + (imm32 << 2);

    // Mux4: se toma el salto del beq solo si Branch & Zero
    assign take_branch = Branch & Zero;
    assign mux4_out    = take_branch ? branch_target : pc_plus4;

    // Destino de j: 4 bits altos de PC+4, índice de 26 bits y dos ceros
    assign jump_target = {pc_plus4[31:28], instr_index, 2'b00};

    // Mux5: j tiene prioridad
    assign next_pc = Jump ? jump_target : mux4_out;

endmodule
