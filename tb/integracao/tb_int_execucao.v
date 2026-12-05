`timescale 1ns/1ps

module tb_int_execucao;
    reg         clk = 0;
    reg  [31:0] instr;
    reg  [31:0] pc;

    wire [1:0]  result_src, pc_src, alu_src_a;
    wire        mem_read, mem_write, alu_src_b, reg_write;
    wire [2:0]  imm_src;
    wire [3:0]  alu_ctrl;
    wire        ecall, ebreak;

    wire [31:0] rd1, rd2, imm_ext, src_a, src_b, alu_res, result;
    wire        zero, lt, ltu;

    integer erros = 0;
    integer testes = 0;

    controller u_ctrl (
        .Instr(instr), .Zero(zero), .LT(lt), .LTU(ltu),
        .ResultSrc(result_src), .MemRead(mem_read), .MemWrite(mem_write),
        .PCSrc(pc_src), .ALUSrcA(alu_src_a), .ALUSrcB(alu_src_b),
        .RegWrite(reg_write), .ImmSrc(imm_src), .ALUControl(alu_ctrl),
        .Ecall(ecall), .Ebreak(ebreak)
    );

    regfile u_rf (
        .clk(clk), .we3(reg_write),
        .a1(instr[19:15]), .a2(instr[24:20]), .a3(instr[11:7]),
        .wd3(result), .rd1(rd1), .rd2(rd2)
    );

    extend     u_ext     (.instr(instr[31:7]), .immsrc(imm_src), .immext(imm_ext));
    mux3 #(32) u_srcamux (.d0(rd1), .d1(pc), .d2(32'b0), .s(alu_src_a), .y(src_a));
    mux2 #(32) u_srcbmux (.d0(rd2), .d1(imm_ext), .s(alu_src_b), .y(src_b));
    alu        u_alu     (.a(src_a), .b(src_b), .alucontrol(alu_ctrl), .result(alu_res), .zero(zero), .lt(lt), .ltu(ltu));
    mux3 #(32) u_wbmux   (.d0(alu_res), .d1(32'b0), .d2(pc + 32'd4), .s(result_src), .y(result));

    always #5 clk = ~clk;

    task executa;
        input [31:0] inst_val;
        input [31:0] pc_val;
        begin
            @(negedge clk);
            instr = inst_val;
            pc    = pc_val;
            @(posedge clk);
            #1;
        end
    endtask

    task verifica_reg;
        input [4:0]  r;
        input [31:0] esperado;
        input [8*32-1:0] nome;
        begin
            testes = testes + 1;
            if (u_rf.rf[r] !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: x%0d=%h (esperado %h)", nome, r, u_rf.rf[r], esperado);
            end
        end
    endtask

    initial begin
        instr = 32'h00000013;
        pc    = 32'h00000100;

        executa(32'h00F00093, 32'h00000100);
        verifica_reg(5'd1, 32'd15, "addi x1 = 15");

        executa(32'hFFB00113, 32'h00000104);
        verifica_reg(5'd2, -32'd5, "addi x2 = -5");

        executa(32'h002081B3, 32'h00000108);
        verifica_reg(5'd3, 32'd10, "add x3 = 10");

        executa(32'h40110233, 32'h0000010C);
        verifica_reg(5'd4, -32'd20, "sub x4 = -20");

        executa(32'h40225293, 32'h00000110);
        verifica_reg(5'd5, -32'd5, "srai x5 = -5");

        executa(32'h12345337, 32'h00000114);
        verifica_reg(5'd6, 32'h12345000, "lui x6");

        executa(32'h00001397, 32'h00000118);
        verifica_reg(5'd7, 32'h00001118, "auipc x7");

        executa(32'h0080046F, 32'h0000011C);
        verifica_reg(5'd8, 32'h00000120, "jal x8 = PC+4");

        if (erros == 0)
            $display("TESTE OK: tb_int_execucao (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_int_execucao (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
