// pc.v
// Contador de programa (PC) del datapath monociclo MIPS de 32 bits.
// Registro de 32 bits que se actualiza en el flanco de subida del reloj.
// El cálculo de PC+4, el destino de beq y el de j se hacen fuera de este
// módulo (lógica de selección del siguiente PC); aquí solo se almacena
// el valor ya seleccionado.

module pc (
    input  wire        clk,      // reloj
    input  wire        reset,    // reset síncrono, activo en alto
    input  wire [31:0] next_pc,  // siguiente PC ya seleccionado (PC+4, beq o j)
    output reg  [31:0] pc_out    // dirección de byte de la instrucción actual
);

    always @(posedge clk) begin
        if (reset)
            pc_out <= 32'h0000_0000;  // dirección inicial
        else
            pc_out <= next_pc;
    end

    // Valor inicial para simulación (evita 'x' antes del primer flanco)
    initial pc_out = 32'h0000_0000;

endmodule
