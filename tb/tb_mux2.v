// tb_mux2.v
// Testbench autoverificable del multiplexor 2 a 1 (issue #7). Combinacional.
// Se prueba con los dos anchos que usa el datapath:
//   WIDTH = 5  como Mux1 (RegDst: rt o rd)
//   WIDTH = 32 como Mux2 (ALUSrc) y Mux3 (MemtoReg)

`timescale 1ns/1ps

module tb_mux2;

    // Mux1: 5 bits
    reg  [4:0]  a5, b5;
    reg         sel5;
    wire [4:0]  out5;

    // Mux2 / Mux3: 32 bits
    reg  [31:0] a32, b32;
    reg         sel32;
    wire [31:0] out32;

    integer errors;
    integer checks;

    mux2 #(.WIDTH(5))  dut5  (.in0(a5),  .in1(b5),  .sel(sel5),  .out(out5));
    mux2 #(.WIDTH(32)) dut32 (.in0(a32), .in1(b32), .sel(sel32), .out(out32));

    task check;
        input [31:0]     got;
        input [31:0]     expected;
        input [8*48-1:0] label;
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

    initial begin
        $dumpfile("tb_mux2.vcd");
        $dumpvars(0, tb_mux2);

        errors = 0;
        checks = 0;

        // ---------------- 5 bits (Mux1: rt = 9, rd = 14) ----------------
        a5 = 5'd9; b5 = 5'd14;
        sel5 = 1'b0; #1 check({27'b0, out5}, 32'd9,  "5 bits, sel = 0 -> in0 (rt, tipo I)");
        sel5 = 1'b1; #1 check({27'b0, out5}, 32'd14, "5 bits, sel = 1 -> in1 (rd, tipo R)");
        a5 = 5'd31; b5 = 5'd0;
        sel5 = 1'b0; #1 check({27'b0, out5}, 32'd31, "5 bits, valor maximo 31");
        sel5 = 1'b1; #1 check({27'b0, out5}, 32'd0,  "5 bits, valor 0");

        // ---------------- 32 bits (Mux2: read_data2 o imm32) ----------------
        a32 = 32'h00000003; b32 = 32'hFFFFFFFB;
        sel32 = 1'b0; #1 check(out32, 32'h00000003, "32 bits, sel = 0 -> in0 (read_data2)");
        sel32 = 1'b1; #1 check(out32, 32'hFFFFFFFB, "32 bits, sel = 1 -> in1 (imm32)");

        // Cambia una entrada sin cambiar sel: la salida la sigue (combinacional)
        b32 = 32'hA5A5A5A5;
        #1 check(out32, 32'hA5A5A5A5, "32 bits, sigue a in1 al cambiar");
        a32 = 32'h12345678;
        #1 check(out32, 32'hA5A5A5A5, "32 bits, ignora in0 con sel = 1");

        // Patrones complementarios: ningun bit se mezcla
        a32 = 32'hFFFF0000; b32 = 32'h0000FFFF;
        sel32 = 1'b0; #1 check(out32, 32'hFFFF0000, "32 bits, patron en in0 sin mezclar bits");
        sel32 = 1'b1; #1 check(out32, 32'h0000FFFF, "32 bits, patron en in1 sin mezclar bits");

        $display("-----------------------------------------");
        if (errors == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS PASARON (%0d/%0d)", checks, checks);
        else
            $display("RESULTADO: %0d FALLO(S) de %0d pruebas", errors, checks);
        $finish;
    end

    initial begin
        #1000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
