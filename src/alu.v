// alu.v
// Unidad aritmético-lógica (ALU) de 32 bits del datapath monociclo MIPS (issue #4).
// Combinacional: el resultado cambia en cuanto cambian las entradas, sin reloj.
//
// La codificación de ALUCtrl (docs/Interfaces.md, sección 6.2) sigue la ALU de
// Patterson y Hennessy, y por eso tiene dos partes:
//   ALUCtrl[2]   = "invertir B": 1 en sub y slt (se calcula A + ~B + 1 = A - B)
//   ALUCtrl[1:0] = qué resultado sale: 00 and, 01 or, 10 suma, 11 slt
//
//   ALUCtrl  operación   resultado
//   000      and         A & B
//   001      or          A | B
//   010      add         A + B
//   110      sub         A - B            (el mismo sumador, con B invertido)
//   111      slt         1 si A < B con signo, si no 0 (usa la resta A - B)
//   otro     no válido   xxxxxxxx (para detectar el error en simulación)
//
// Zero = 1 cuando el resultado es 0. La usa beq: resta rs - rt y, si da 0,
// los registros son iguales y se toma el salto.
//
// No hay excepción por desbordamiento: add y sub se comportan como addu y subu
// (el resultado se trunca a 32 bits), que es lo que pide el modelo del proyecto.

module alu (
    input  wire [31:0] alu_a,       // operando A (read_data1, registro rs)
    input  wire [31:0] alu_b,       // operando B (salida de Mux2: rt o inmediato)
    input  wire [2:0]  ALUCtrl,     // operación, viene de alu_control
    output reg  [31:0] alu_result,  // resultado
    output wire        Zero         // 1 si alu_result == 0
);

    localparam ALU_AND = 3'b000;
    localparam ALU_OR  = 3'b001;
    localparam ALU_ADD = 3'b010;
    localparam ALU_SUB = 3'b110;
    localparam ALU_SLT = 3'b111;

    // Un solo sumador para add, sub y slt.
    // Con ALUCtrl[2] = 1: B se invierte y entra un acarreo de 1 -> A + ~B + 1 = A - B
    wire        b_invert = ALUCtrl[2];
    wire [31:0] b_in     = b_invert ? ~alu_b : alu_b;
    wire [31:0] sum      = alu_a + b_in + {31'b0, b_invert};

    // Desbordamiento con signo: los dos sumandos tienen el mismo signo
    // y el resultado sale con el signo contrario.
    wire overflow = (alu_a[31] == b_in[31]) && (sum[31] != alu_a[31]);

    // slt: A < B si A - B es negativo. Si la resta se desborda, el bit de
    // signo queda al revés, así que se corrige con el desbordamiento.
    wire less = sum[31] ^ overflow;

    always @(*) begin
        case (ALUCtrl)
            ALU_AND:          alu_result = alu_a & alu_b;
            ALU_OR:           alu_result = alu_a | alu_b;
            ALU_ADD, ALU_SUB: alu_result = sum;
            ALU_SLT:          alu_result = {31'b0, less};
            default:          alu_result = 32'hxxxx_xxxx;  // código no válido
        endcase
    end

    assign Zero = (alu_result == 32'h0000_0000);

endmodule
