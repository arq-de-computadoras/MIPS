`timescale 1ns/1ps
// ============================================================================
// control_unit - Unidad de control principal (issue #10)
//
// Combinacional. Decodifica el opcode (instruction[31:26]) y genera las
// senales de control de la tabla de la seccion 7 de docs/interfaces.md.
//
// Las "x" (no importa) de la tabla se implementan como 0, para que no haya
// valores X en las formas de onda. Un opcode no soportado pone TODAS las
// senales en 0: no escribe registros ni memoria y no salta (PC + 4).
// ============================================================================
module control_unit (
    input  wire [5:0] opcode,
    output wire       RegDst,
    output wire       ALUSrc,
    output wire       MemtoReg,
    output wire       RegWrite,
    output wire       MemRead,
    output wire       MemWrite,
    output wire       Branch,
    output wire       Jump,
    output wire       ExtOp,
    output wire [2:0] ALUOp
);

    // Opcodes (codificacion clasica de Patterson y Hennessy)
    localparam OP_RTYPE = 6'b000000;
    localparam OP_ADDI  = 6'b001000;
    localparam OP_SLTI  = 6'b001010;
    localparam OP_ANDI  = 6'b001100;
    localparam OP_ORI   = 6'b001101;
    localparam OP_LW    = 6'b100011;
    localparam OP_SW    = 6'b101011;
    localparam OP_BEQ   = 6'b000100;
    localparam OP_J     = 6'b000010;

    // Palabra de control: un bit por senal, en el mismo orden que la tabla
    reg [11:0] ctrl;

    assign {RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite,
            Branch, Jump, ExtOp, ALUOp} = ctrl;

    always @(*) begin
        case (opcode)
            //                RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch Jump ExtOp ALUOp
            OP_RTYPE: ctrl = {1'b1,  1'b0,  1'b0,    1'b1,    1'b0,   1'b0,    1'b0,  1'b0, 1'b0, 3'b010};
            OP_ADDI:  ctrl = {1'b0,  1'b1,  1'b0,    1'b1,    1'b0,   1'b0,    1'b0,  1'b0, 1'b0, 3'b000};
            OP_SLTI:  ctrl = {1'b0,  1'b1,  1'b0,    1'b1,    1'b0,   1'b0,    1'b0,  1'b0, 1'b0, 3'b101};
            OP_ANDI:  ctrl = {1'b0,  1'b1,  1'b0,    1'b1,    1'b0,   1'b0,    1'b0,  1'b0, 1'b1, 3'b011};
            OP_ORI:   ctrl = {1'b0,  1'b1,  1'b0,    1'b1,    1'b0,   1'b0,    1'b0,  1'b0, 1'b1, 3'b100};
            OP_LW:    ctrl = {1'b0,  1'b1,  1'b1,    1'b1,    1'b1,   1'b0,    1'b0,  1'b0, 1'b0, 3'b000};
            OP_SW:    ctrl = {1'b0,  1'b1,  1'b0,    1'b0,    1'b0,   1'b1,    1'b0,  1'b0, 1'b0, 3'b000};
            OP_BEQ:   ctrl = {1'b0,  1'b0,  1'b0,    1'b0,    1'b0,   1'b0,    1'b1,  1'b0, 1'b0, 3'b001};
            OP_J:     ctrl = {1'b0,  1'b0,  1'b0,    1'b0,    1'b0,   1'b0,    1'b0,  1'b1, 1'b0, 3'b000};
            default:  ctrl = 12'b0;  // opcode no soportado: no altera el estado
        endcase
    end

endmodule
