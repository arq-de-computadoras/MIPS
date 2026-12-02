// tb_register_file.v
// Testbench autoverificable del banco de registros (issue #6).
// Precarga desde mem/tests/regs_tb.hex: r8 = 5, r9 = 3, r10 = -3, r31 = 0x12345678,
// y la línea 0 vale FFFFFFFF a propósito para comprobar que $zero la ignora.
//
// Casos: precarga, lectura en los dos puertos, escritura solo en el flanco de
// subida, RegWrite = 0 no escribe, $zero nunca cambia, leer y escribir el mismo
// registro en un ciclo y una pasada por los 31 registros escribibles.

`timescale 1ns/1ps

module tb_register_file;

    reg         clk;
    reg         RegWrite;
    reg  [4:0]  read_reg1;
    reg  [4:0]  read_reg2;
    reg  [4:0]  write_reg;
    reg  [31:0] write_data;
    wire [31:0] read_data1;
    wire [31:0] read_data2;

    integer errors;
    integer checks;
    integer r;
    integer bad;

    register_file #(
        .REGS_FILE("mem/tests/regs_tb.hex")
    ) dut (
        .clk       (clk),
        .RegWrite  (RegWrite),
        .read_reg1 (read_reg1),
        .read_reg2 (read_reg2),
        .write_reg (write_reg),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check;
        input [31:0]     got;
        input [31:0]     expected;
        input [8*44-1:0] label;
        begin
            checks = checks + 1;
            if (got === expected)
                $display("PASS  %0s | %h", label, got);
            else begin
                $display("FAIL  %0s | %h (esp %h)", label, got, expected);
                errors = errors + 1;
            end
        end
    endtask

    // Lee dos registros a la vez (a mitad de ciclo)
    task read2;
        input [4:0] a;
        input [4:0] b;
        begin
            read_reg1 = a;
            read_reg2 = b;
            #1;
        end
    endtask

    // Escribe un registro durante un flanco de subida (como lo haría una instrucción)
    task write_reg_task;
        input [4:0]  n;
        input [31:0] d;
        begin
            @(negedge clk);
            write_reg = n; write_data = d; RegWrite = 1'b1;
            @(negedge clk);
            RegWrite = 1'b0;
        end
    endtask

    initial begin
        $dumpfile("tb_register_file.vcd");
        $dumpvars(0, tb_register_file);

        errors = 0;
        checks = 0;
        RegWrite = 1'b0; write_reg = 5'd0; write_data = 32'h0;
        read_reg1 = 5'd0; read_reg2 = 5'd0;

        // ---------------- precarga ----------------
        @(negedge clk);
        read2(5'd8, 5'd9);
        check(read_data1, 32'd5, "precarga r8 ($t0) = 5 por el puerto 1");
        check(read_data2, 32'd3, "precarga r9 ($t1) = 3 por el puerto 2");
        read2(5'd10, 5'd31);
        check(read_data1, 32'hFFFFFFFD, "precarga r10 ($t2) = -3");
        check(read_data2, 32'h12345678, "precarga r31 ($ra)");
        read2(5'd0, 5'd11);
        check(read_data1, 32'h00000000, "$zero ignora el FFFFFFFF del archivo");
        check(read_data2, 32'h00000000, "registro no precargado = 0");
        check(dut.regs[0], 32'h00000000, "arreglo interno regs[0] = 0");

        // ---------------- escritura en el flanco ----------------
        @(negedge clk);
        write_reg = 5'd12; write_data = 32'hCAFEF00D; RegWrite = 1'b1;
        read2(5'd12, 5'd12);
        check(read_data1, 32'h00000000, "antes del flanco r12 sigue igual");
        @(posedge clk); #1;
        check(read_data1, 32'hCAFEF00D, "despues del flanco r12 = CAFEF00D (puerto 1)");
        check(read_data2, 32'hCAFEF00D, "el mismo valor por el puerto 2");
        @(negedge clk); RegWrite = 1'b0;

        // ---------------- RegWrite = 0 no escribe ----------------
        @(negedge clk);
        write_reg = 5'd12; write_data = 32'hFFFFFFFF; RegWrite = 1'b0;
        @(posedge clk); #1;
        read2(5'd12, 5'd0);
        check(read_data1, 32'hCAFEF00D, "RegWrite = 0: r12 no cambia");

        // ---------------- $zero nunca cambia ----------------
        write_reg_task(5'd0, 32'hDEADBEEF);
        read2(5'd0, 5'd0);
        check(read_data1, 32'h00000000, "escribir en $zero: sigue en 0 (puerto 1)");
        check(read_data2, 32'h00000000, "escribir en $zero: sigue en 0 (puerto 2)");

        // ---------------- leer y escribir el mismo registro en un ciclo ----------------
        // Como en add $t0, $t0, $t1: se lee el valor viejo y el nuevo entra en el flanco
        @(negedge clk);
        read2(5'd8, 5'd9);
        write_reg = 5'd8; write_data = read_data1 + read_data2; RegWrite = 1'b1;
        #1 check(read_data1, 32'd5, "mismo ciclo: se lee el $t0 viejo (5)");
        @(posedge clk); #1;
        check(read_data1, 32'd8, "en el flanco se guarda 5 + 3 = 8");
        @(negedge clk); RegWrite = 1'b0;

        // ---------------- los 31 registros escribibles ----------------
        for (r = 1; r < 32; r = r + 1)
            write_reg_task(r[4:0], 32'hA0000000 + r);
        bad = 0;
        for (r = 0; r < 32; r = r + 1) begin
            read2(r[4:0], 5'd31 - r[4:0]);
            if (read_data1 !== ((r == 0) ? 32'h0 : 32'hA0000000 + r)) bad = bad + 1;
            if (read_data2 !== ((r == 31) ? 32'h0 : 32'hA0000000 + (31 - r))) bad = bad + 1;
        end
        checks = checks + 1;
        if (bad == 0)
            $display("PASS  los 31 registros guardan su valor y no se pisan | 64 lecturas");
        else begin
            $display("FAIL  pasada por los 32 registros: %0d lecturas incorrectas", bad);
            errors = errors + 1;
        end

        $display("-----------------------------------------");
        if (errors == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", checks, checks);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", errors, checks);
        $finish;
    end

    initial begin
        #5000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
