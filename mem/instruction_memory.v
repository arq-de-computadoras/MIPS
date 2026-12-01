// instruction_memory.v
// Memoria de instrucciones del datapath monociclo MIPS de 32 bits.
// Organización: palabras de 32 bits por posición.
// Lectura combinacional; solo lectura. Precarga con $readmemh desde mem/.

module instruction_memory #(
    parameter ADDR_BITS = 8,                    // 2^8 = 256 palabras (1 KB)
    parameter MEM_FILE  = "mem/program.hex"     // archivo de precarga
)(
    input  wire [31:0] addr,         // PC: dirección de byte alineada a 4
    output wire [31:0] instruction   // instrucción de 32 bits
);

    localparam DEPTH = 1 << ADDR_BITS;

    reg [31:0] mem [0:DEPTH-1];

    integer i;
    initial begin
        // Se rellena con 0 (nop) para evitar 'x' en posiciones sin cubrir.
        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = 32'h0000_0000;
        $readmemh(MEM_FILE, mem);
    end

    // PC / 4 como índice: se descartan los 2 bits bajos.
    assign instruction = mem[addr[ADDR_BITS+1:2]];

endmodule
