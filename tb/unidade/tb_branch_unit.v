`timescale 1ns/1ps

module tb_branch_unit;
    reg  [31:0] a, b;
    reg  [2:0]  funct3;

    wire [31:0] instr = {17'b0, funct3, 5'b0, 7'b1100011};
    wire [31:0] alu_res;
    wire        zero, lt, ltu;
    wire [1:0]  result_src, pc_src, alu_src_a;
    wire        mem_read, mem_write, alu_src_b, reg_write;
    wire [2:0]  imm_sel;
    wire [3:0]  alu_ctrl;
    wire        ecall, ebreak;

    wire        take = (pc_src == 2'b01);

    integer erros = 0;
    integer testes = 0;

    alu u_alu (
        .a(a), .b(b), .alucontrol(alu_ctrl),
        .result(alu_res), .zero(zero), .lt(lt), .ltu(ltu)
    );

    controller u_ctrl (
        .Instr(instr), .Zero(zero), .LT(lt), .LTU(ltu),
        .ResultSrc(result_src), .MemRead(mem_read), .MemWrite(mem_write),
        .PCSrc(pc_src), .ALUSrcA(alu_src_a), .ALUSrcB(alu_src_b),
        .RegWrite(reg_write), .ImmSrc(imm_sel), .ALUControl(alu_ctrl),
        .Ecall(ecall), .Ebreak(ebreak)
    );

    task verifica;
        input [2:0]  f3;
        input [31:0] va, vb;
        input        esperado;
        input [8*32-1:0] nome;
        begin
            funct3 = f3;
            a = va;
            b = vb;
            #1;
            testes = testes + 1;
            if (take !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: f3=%b a=%h b=%h -> take=%b (esperado %b)",
                         nome, f3, va, vb, take, esperado);
            end
        end
    endtask

    initial begin

        verifica(3'b000, 32'd5,          32'd5,          1'b1, "beq igual");
        verifica(3'b000, -32'd1,         32'd1,          1'b0, "beq -1 vs 1");

        verifica(3'b001, -32'd1,         32'd1,          1'b1, "bne -1 vs 1");
        verifica(3'b001, 32'd42,         32'd42,         1'b0, "bne igual");

        verifica(3'b100, -32'd1,         32'd1,          1'b1, "blt -1 < 1");
        verifica(3'b100, 32'd1,          -32'd1,         1'b0, "blt 1 < -1");
        verifica(3'b100, 32'h80000000,   32'h7FFFFFFF,   1'b1, "blt min < max");
        verifica(3'b100, 32'd5,          32'd5,          1'b0, "blt igual");

        verifica(3'b101, 32'd1,          -32'd1,         1'b1, "bge 1 >= -1");
        verifica(3'b101, 32'd5,          32'd5,          1'b1, "bge igual");
        verifica(3'b101, -32'd1,         32'd1,          1'b0, "bge -1 >= 1");

        verifica(3'b110, 32'd1,          -32'd1,         1'b1, "bltu 1 < 0xFFFFFFFF");
        verifica(3'b110, -32'd1,         32'd1,          1'b0, "bltu 0xFFFFFFFF < 1");
        verifica(3'b110, 32'h7FFFFFFF,   32'h80000000,   1'b1, "bltu 7fff < 8000");

        verifica(3'b111, -32'd1,         32'd1,          1'b1, "bgeu 0xFFFFFFFF >= 1");
        verifica(3'b111, 32'd7,          32'd7,          1'b1, "bgeu igual");
        verifica(3'b111, 32'd1,          -32'd1,         1'b0, "bgeu 1 >= 0xFFFFFFFF");

        if (erros == 0)
            $display("TESTE OK: tb_branch_unit (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_branch_unit (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
