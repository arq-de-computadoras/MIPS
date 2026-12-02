// register_file.v
// Banco de 32 registros de 32 bits del datapath monociclo MIPS (issue #6).
//
//   - Dos lecturas combinacionales: read_data1 = R[read_reg1] (rs) y
//     read_data2 = R[read_reg2] (rt). Cambian en cuanto cambia el número de registro.
//   - Una escritura en el flanco de subida: si RegWrite = 1, R[write_reg] <= write_data.
//   - El registro 0 ($zero) siempre se lee como 0 y descarta cualquier escritura.
//
// Equivalencia con el diagrama de clase: read_reg1 = AR1, read_reg2 = AR2,
// write_reg = AW, write_data = DW, read_data1 = DR1, read_data2 = DR2, RegWrite = en_BR.
//
// Lectura y escritura del mismo registro en el mismo ciclo: la lectura entrega el
// valor anterior y el nuevo se guarda en el flanco. Es lo correcto en monociclo:
// en add $t0, $t0, $t1 se suma el $t0 viejo y el resultado se escribe al final del ciclo.
//
// Precarga: todos los registros arrancan en 0 y después se lee REGS_FILE con
// $readmemh (línea N = registro N). Con REGS_FILE = "" no se lee ningún archivo.
// El arreglo interno se llama regs (los testbenches lo leen por jerarquía).

module register_file #(
    parameter REGS_FILE = "mem/regs_init.hex"
) (
    input  wire        clk,         // reloj
    input  wire        RegWrite,    // habilita la escritura (en_BR)
    input  wire [4:0]  read_reg1,   // número del registro a leer 1 (rs)
    input  wire [4:0]  read_reg2,   // número del registro a leer 2 (rt)
    input  wire [4:0]  write_reg,   // número del registro destino (salida de Mux1)
    input  wire [31:0] write_data,  // dato a escribir (salida de Mux3)
    output wire [31:0] read_data1,  // contenido del registro 1
    output wire [31:0] read_data2   // contenido del registro 2
);

    reg [31:0] regs [0:31];

    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'h0000_0000;
        if (REGS_FILE != "")
            $readmemh(REGS_FILE, regs);
        regs[0] = 32'h0000_0000;  // $zero vale 0 aunque el archivo diga otra cosa
    end

    // Escritura síncrona; nunca en el registro 0
    always @(posedge clk) begin
        if (RegWrite && write_reg != 5'd0)
            regs[write_reg] <= write_data;
    end

    // Lecturas combinacionales; el registro 0 siempre se lee como 0
    assign read_data1 = (read_reg1 == 5'd0) ? 32'h0000_0000 : regs[read_reg1];
    assign read_data2 = (read_reg2 == 5'd0) ? 32'h0000_0000 : regs[read_reg2];

endmodule
