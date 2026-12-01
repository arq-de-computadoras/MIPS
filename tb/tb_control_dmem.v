`timescale 1ns/1ps
// ============================================================================
// tb_control_dmem - Prueba en conjunto de control_unit + data_memory
//                   (issues #9 y #10)
//
// Simula la parte de memoria del datapath: la unidad de control recibe el
// opcode y sus senales MemRead/MemWrite manejan la memoria de datos. Mux3
// (MemtoReg) elige que se escribiria en el banco de registros.
//   - alu_result: direccion que calcularia la ALU (rs + offset)
//   - read_data2: valor del registro rt (dato que guarda sw)
//
// Correr con los scripts del repo:
//   ./scripts/run_all.sh control_dmem        (Linux / macOS)
//   .\scripts\run_all.ps1 control_dmem     (Windows)
// (Mux3 se describe aqui con un assign; en el top sera una instancia de mux2)
// ============================================================================
module tb_control_dmem;

    reg         clk;
    reg  [5:0]  opcode;
    reg  [31:0] alu_result;
    reg  [31:0] read_data2;

    wire        RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite;
    wire        Branch, Jump, ExtOp;
    wire [2:0]  ALUOp;
    wire [31:0] mem_read_data;
    wire [31:0] write_data;     // salida de Mux3 hacia el banco de registros

    integer pass_count;
    integer fail_count;

    control_unit u_ctrl (
        .opcode   (opcode),
        .RegDst   (RegDst),
        .ALUSrc   (ALUSrc),
        .MemtoReg (MemtoReg),
        .RegWrite (RegWrite),
        .MemRead  (MemRead),
        .MemWrite (MemWrite),
        .Branch   (Branch),
        .Jump     (Jump),
        .ExtOp    (ExtOp),
        .ALUOp    (ALUOp)
    );

    data_memory #(
        .ADDR_BITS (8),
        .MEM_FILE  ("")
    ) u_dmem (
        .clk        (clk),
        .MemRead    (MemRead),
        .MemWrite   (MemWrite),
        .addr       (alu_result),
        .write_data (read_data2),
        .read_data  (mem_read_data)
    );

    // Mux3: MemtoReg = 0 -> alu_result, MemtoReg = 1 -> mem_read_data
    assign write_data = MemtoReg ? mem_read_data : alu_result;

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // ------------------------------------------------------------------
    // Ejecuta una "instruccion" durante un ciclo completo
    // ------------------------------------------------------------------
    task exec;
        input [5:0]  op;
        input [31:0] a;
        input [31:0] d;
        begin
            @(negedge clk);
            opcode = op; alu_result = a; read_data2 = d;
            #1;
        end
    endtask

    task check32;
        input [31:0]   got;
        input [31:0]   expected;
        input [8*56:1] label;
        begin
            if (got === expected) begin
                $display("PASS  %0s = 0x%08h", label, got);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL  %0s = 0x%08h, se esperaba 0x%08h", label, got, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    task check1;
        input          got;
        input          expected;
        input [8*56:1] label;
        begin
            if (got === expected) begin
                $display("PASS  %0s = %b", label, got);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL  %0s = %b, se esperaba %b", label, got, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    localparam OP_RTYPE = 6'b000000, OP_LW = 6'b100011, OP_SW = 6'b101011,
               OP_BEQ   = 6'b000100, OP_J  = 6'b000010, OP_BAD = 6'b111111;

    initial begin
        $dumpfile("tb_control_dmem.vcd");
        $dumpvars(0, tb_control_dmem);

        pass_count = 0; fail_count = 0;
        opcode = OP_RTYPE; alu_result = 32'h0; read_data2 = 32'h0;

        $display("--- sw guarda read_data2 en Memoria[alu_result] ---");
        exec(OP_SW, 32'h008, 32'hCAFE0001);
        check1(MemWrite, 1'b1, "sw: MemWrite");
        check1(RegWrite, 1'b0, "sw: RegWrite");
        exec(OP_SW, 32'h00C, 32'h000000DC);

        $display("--- lw lee Memoria[alu_result] y Mux3 deja pasar el dato ---");
        exec(OP_LW, 32'h008, 32'h0);
        check1(MemRead, 1'b1, "lw: MemRead");
        check1(RegWrite, 1'b1, "lw: RegWrite");
        check32(mem_read_data, 32'hCAFE0001, "lw 0x008: mem_read_data");
        check32(write_data, 32'hCAFE0001, "lw 0x008: dato hacia el registro");
        exec(OP_LW, 32'h00C, 32'h0);
        check32(write_data, 32'h000000DC, "lw 0x00C: dato hacia el registro");

        $display("--- tipo R: no toca la memoria; Mux3 deja pasar alu_result ---");
        exec(OP_RTYPE, 32'h008, 32'hFFFFFFFF);
        check1(MemWrite, 1'b0, "R: MemWrite");
        check32(mem_read_data, 32'h00000000, "R: mem_read_data (MemRead = 0)");
        check32(write_data, 32'h00000008, "R: dato hacia el registro = alu_result");

        $display("--- beq, j y opcode no soportado no escriben en memoria ---");
        exec(OP_BEQ, 32'h008, 32'hFFFFFFFF);
        exec(OP_J,   32'h008, 32'hFFFFFFFF);
        exec(OP_BAD, 32'h008, 32'hFFFFFFFF);
        exec(OP_LW,  32'h008, 32'h0);
        check32(mem_read_data, 32'hCAFE0001, "0x008 sigue intacto");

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
