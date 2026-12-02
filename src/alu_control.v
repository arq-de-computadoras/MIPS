// alu_control.v
// Control de la ALU del datapath monociclo MIPS (issue #5). Combinacional.
//
// Es el segundo nivel del control: la unidad de control principal solo mira el
// opcode y manda ALUOp ("qué tipo de operación"); este módulo lo combina con el
// campo funct (instruction[5:0]) y decide la operación exacta de la ALU.
// funct solo importa en las instrucciones tipo R (ALUOp = 010).
//
// docs/Interfaces.md, secciones 6.1 a 6.3:
//
//   ALUOp  instrucciones   funct     ALUCtrl  operación
//   000    lw, sw, addi    (ignora)  010      add
//   001    beq             (ignora)  110      sub
//   010    tipo R          100000    010      add
//                          100010    110      sub
//                          100100    000      and
//                          100101    001      or
//                          101010    111      slt
//                          otro      xxx      no soportado
//   011    andi            (ignora)  000      and
//   100    ori             (ignora)  001      or
//   101    slti            (ignora)  111      slt
//   otro   (no se usa)     (ignora)  xxx      no válido
//
// Las combinaciones no soportadas dan xxx para que el error se vea en la
// simulación (la ALU también responde con xxx).

module alu_control (
    input  wire [2:0] ALUOp,    // tipo de operación, viene de control_unit
    input  wire [5:0] funct,    // instruction[5:0], solo cuenta en tipo R
    output reg  [2:0] ALUCtrl   // operación para la ALU
);

    // ALUOp (control_unit -> alu_control)
    localparam OP_ADD   = 3'b000;  // lw, sw, addi
    localparam OP_SUB   = 3'b001;  // beq
    localparam OP_RTYPE = 3'b010;  // tipo R: depende de funct
    localparam OP_AND   = 3'b011;  // andi
    localparam OP_OR    = 3'b100;  // ori
    localparam OP_SLT   = 3'b101;  // slti

    // funct de las instrucciones tipo R
    localparam F_ADD = 6'b100000;
    localparam F_SUB = 6'b100010;
    localparam F_AND = 6'b100100;
    localparam F_OR  = 6'b100101;
    localparam F_SLT = 6'b101010;

    // ALUCtrl (alu_control -> alu)
    localparam ALU_AND = 3'b000;
    localparam ALU_OR  = 3'b001;
    localparam ALU_ADD = 3'b010;
    localparam ALU_SUB = 3'b110;
    localparam ALU_SLT = 3'b111;

    always @(*) begin
        case (ALUOp)
            OP_ADD: ALUCtrl = ALU_ADD;
            OP_SUB: ALUCtrl = ALU_SUB;
            OP_RTYPE:
                case (funct)
                    F_ADD:   ALUCtrl = ALU_ADD;
                    F_SUB:   ALUCtrl = ALU_SUB;
                    F_AND:   ALUCtrl = ALU_AND;
                    F_OR:    ALUCtrl = ALU_OR;
                    F_SLT:   ALUCtrl = ALU_SLT;
                    default: ALUCtrl = 3'bxxx;   // funct no soportado
                endcase
            OP_AND: ALUCtrl = ALU_AND;
            OP_OR:  ALUCtrl = ALU_OR;
            OP_SLT: ALUCtrl = ALU_SLT;
            default: ALUCtrl = 3'bxxx;           // ALUOp no usado (110, 111)
        endcase
    end

endmodule
