`timescale 1ns/1ps
// ============================================================================
// data_memory - Memoria de datos (issue #9)
//
// Organizacion (ver docs/interfaces.md, secciones 2 y 4.9):
//   - 2^ADDR_BITS palabras de 32 bits (256 palabras = 1 KB por defecto).
//   - addr es una direccion de BYTE alineada a 4. El indice de palabra es
//     addr[ADDR_BITS+1:2]; los 2 bits bajos se descartan y los bits por
//     encima del rango se ignoran (la direccion se "enrolla").
//   - Escritura en el flanco de subida de clk cuando MemWrite = 1 (sw).
//   - Lectura combinacional cuando MemRead = 1 (lw); si MemRead = 0,
//     read_data vale 0.
//
// Precarga:
//   - Todas las posiciones arrancan en 0 y despues se carga MEM_FILE con
//     $readmemh: una palabra de 32 bits por linea, 8 digitos hex, sin 0x.
//     La linea N del archivo va a la palabra N (direccion de byte 4*N).
//   - Con MEM_FILE = "" no se carga ningun archivo (todo queda en 0).
//   - El archivo puede tener menos de 2^ADDR_BITS lineas. Icarus muestra el
//     aviso "Not enough words in the file"; es normal y el resto queda en 0.
// ============================================================================
module data_memory #(
    parameter ADDR_BITS = 8,
    parameter MEM_FILE  = "mem/dmem_init.hex"
) (
    input  wire        clk,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [31:0] addr,
    input  wire [31:0] write_data,
    output wire [31:0] read_data
);

    localparam DEPTH = 1 << ADDR_BITS;

    reg [31:0] mem [0:DEPTH-1];

    wire [ADDR_BITS-1:0] word_index = addr[ADDR_BITS+1:2];

    // Estado inicial: ceros + archivo de precarga
    integer i;
    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            mem[i] = 32'h00000000;
        if (MEM_FILE != "")
            $readmemh(MEM_FILE, mem);
    end

    // Escritura sincrona (sw)
    always @(posedge clk) begin
        if (MemWrite)
            mem[word_index] <= write_data;
    end

    // Lectura combinacional (lw)
    assign read_data = MemRead ? mem[word_index] : 32'h00000000;

    // Solo simulacion: aviso si se accede a una direccion no alineada
    always @(posedge clk) begin
        if ((MemRead || MemWrite) && (addr[1:0] != 2'b00))
            $display("AVISO data_memory: direccion no alineada 0x%08h (t=%0t)", addr, $time);
    end

endmodule
