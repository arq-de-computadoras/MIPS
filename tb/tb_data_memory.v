`timescale 1ns/1ps
// ============================================================================
// tb_data_memory - Testbench de la memoria de datos (issue #9)
//
// Correr con los scripts del repo:
//   ./scripts/run_all.sh data_memory        (Linux / macOS)
//   .\scripts\run_all.ps1 data_memory     (Windows)
//
// Precarga: mem/tests/dmem_tb.hex
//   0x000 = 500 (0x1F4), 0x004 = 780 (0x30C), 0x008 = 609 (0x261), 0x00C = 0xDEADBEEF
// ============================================================================
module tb_data_memory;

    reg         clk;
    reg         MemRead;
    reg         MemWrite;
    reg  [31:0] addr;
    reg  [31:0] write_data;
    wire [31:0] read_data;

    integer pass_count;
    integer fail_count;

    data_memory #(
        .ADDR_BITS (8),
        .MEM_FILE  ("mem/tests/dmem_tb.hex")
    ) dut (
        .clk        (clk),
        .MemRead    (MemRead),
        .MemWrite   (MemWrite),
        .addr       (addr),
        .write_data (write_data),
        .read_data  (read_data)
    );

    // Reloj de 10 ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // ------------------------------------------------------------------
    // Tareas
    // ------------------------------------------------------------------
    task check;
        input [31:0]    expected;
        input [8*48:1]  label;
        begin
            if (read_data === expected) begin
                $display("PASS  %0s: read_data = 0x%08h", label, read_data);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL  %0s: read_data = 0x%08h, se esperaba 0x%08h", label, read_data, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Lee (MemRead = 1) y compara
    task read_check;
        input [31:0]    a;
        input [31:0]    expected;
        input [8*48:1]  label;
        begin
            @(negedge clk);
            addr = a; MemRead = 1'b1; MemWrite = 1'b0;
            #1 check(expected, label);
        end
    endtask

    // Escribe una palabra durante un flanco de subida (como sw)
    task write_word;
        input [31:0] a;
        input [31:0] d;
        begin
            @(negedge clk);
            addr = a; write_data = d; MemWrite = 1'b1; MemRead = 1'b0;
            @(negedge clk);
            MemWrite = 1'b0;
        end
    endtask

    // ------------------------------------------------------------------
    // Pruebas
    // ------------------------------------------------------------------
    initial begin
        $dumpfile("tb_data_memory.vcd");
        $dumpvars(0, tb_data_memory);

        pass_count = 0; fail_count = 0;
        MemRead = 1'b0; MemWrite = 1'b0; addr = 32'h0; write_data = 32'h0;

        $display("--- 1. Precarga desde mem/tests/dmem_tb.hex ---");
        read_check(32'h000, 32'h000001F4, "precarga 0x000 = 500");
        read_check(32'h004, 32'h0000030C, "precarga 0x004 = 780");
        read_check(32'h008, 32'h00000261, "precarga 0x008 = 609");
        read_check(32'h00C, 32'hDEADBEEF, "precarga 0x00C");
        read_check(32'h040, 32'h00000000, "posicion no precargada = 0");

        $display("--- 2. MemRead = 0 -> read_data = 0 ---");
        @(negedge clk);
        addr = 32'h004; MemRead = 1'b0; MemWrite = 1'b0;
        #1 check(32'h00000000, "0x004 con MemRead = 0");

        $display("--- 3. Escritura y lectura (sw y lw) ---");
        write_word(32'h010, 32'h12345678);
        read_check(32'h010, 32'h12345678, "escritura en 0x010");
        write_word(32'h3FC, 32'hA5A5A5A5);
        read_check(32'h3FC, 32'hA5A5A5A5, "ultima palabra 0x3FC");
        write_word(32'h004, 32'h000000DC);
        read_check(32'h004, 32'h000000DC, "sobrescribe 0x004 con 220");
        read_check(32'h000, 32'h000001F4, "0x000 no cambio");
        read_check(32'h008, 32'h00000261, "0x008 no cambio");

        $display("--- 4. La escritura ocurre en el flanco de subida ---");
        @(negedge clk);
        addr = 32'h020; write_data = 32'hCAFEF00D; MemWrite = 1'b1; MemRead = 1'b1;
        #1 check(32'h00000000, "antes del flanco sigue el valor viejo");
        @(posedge clk); #1;
        check(32'hCAFEF00D, "despues del flanco ya esta el nuevo");
        @(negedge clk); MemWrite = 1'b0;

        $display("--- 5. MemWrite = 0 no escribe ---");
        @(negedge clk);
        addr = 32'h010; write_data = 32'hFFFFFFFF; MemWrite = 1'b0; MemRead = 1'b0;
        @(negedge clk);
        read_check(32'h010, 32'h12345678, "0x010 conserva su valor");

        $display("--- 6. Direccion fuera de rango se enrolla ---");
        read_check(32'h400, 32'h000001F4, "0x400 -> palabra 0");

        $display("-----------------------------------------");
        if (fail_count == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", pass_count, pass_count);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", fail_count, pass_count + fail_count);
        $finish;
    end

    // Evita que la simulación se cuelgue si algo falla
    initial begin
        #10000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
