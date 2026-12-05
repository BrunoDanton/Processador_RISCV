`timescale 1ns/1ps

module tb_int_memoria;
    reg         clk = 0;
    reg  [31:0] instr;
    reg  [31:0] base_addr, store_val;

    wire [1:0]  result_src, pc_src, alu_src_a;
    wire        mem_read, mem_write, alu_src_b, reg_write;
    wire [2:0]  imm_src;
    wire [3:0]  alu_ctrl;
    wire        zero, lt, ltu, ecall, ebreak;
    wire [31:0] imm_ext, eff_addr, read_data;
    wire        fault;

    integer erros = 0;
    integer testes = 0;

    controller u_ctrl (
        .Instr(instr), .Zero(zero), .LT(lt), .LTU(ltu),
        .ResultSrc(result_src), .MemRead(mem_read), .MemWrite(mem_write),
        .PCSrc(pc_src), .ALUSrcA(alu_src_a), .ALUSrcB(alu_src_b),
        .RegWrite(reg_write), .ImmSrc(imm_src), .ALUControl(alu_ctrl),
        .Ecall(ecall), .Ebreak(ebreak)
    );

    extend u_ext (.instr(instr[31:7]), .immsrc(imm_src), .immext(imm_ext));
    alu    u_alu (.a(base_addr), .b(imm_ext), .alucontrol(alu_ctrl), .result(eff_addr), .zero(zero), .lt(lt), .ltu(ltu));
    dmem   u_dmem (
        .clk(clk), .re(mem_read), .we(mem_write),
        .funct3(instr[14:12]), .a(eff_addr), .wd(store_val),
        .rd(read_data), .fault(fault)
    );

    always #5 clk = ~clk;

    function [31:0] enc_store;
        input [2:0]  f3;
        input [11:0] imm;
        begin
            enc_store = {imm[11:5], 5'd2, 5'd1, f3, imm[4:0], 7'b0100011};
        end
    endfunction

    function [31:0] enc_load;
        input [2:0]  f3;
        input [11:0] imm;
        begin
            enc_load = {imm, 5'd1, f3, 5'd3, 7'b0000011};
        end
    endfunction

    task faz_store;
        input [2:0]  f3;
        input [31:0] base;
        input [11:0] off;
        input [31:0] val;
        input        exp_fault;
        input [8*32-1:0] nome;
        begin
            @(negedge clk);
            base_addr = base;
            store_val = val;
            instr     = enc_store(f3, off);
            #1;
            testes = testes + 1;
            if (fault !== exp_fault) begin
                erros = erros + 1;
                $display("ERRO %0s: fault=%b (esperado %b) em addr=%h", nome, fault, exp_fault, eff_addr);
            end
            @(posedge clk);
            @(negedge clk);
            instr = 32'h00000013;
        end
    endtask

    task verifica_load;
        input [2:0]  f3;
        input [31:0] base;
        input [11:0] off;
        input [31:0] esperado;
        input [8*32-1:0] nome;
        begin
            @(negedge clk);
            base_addr = base;
            instr     = enc_load(f3, off);
            #1;
            testes = testes + 1;
            if (fault !== 1'b0 || read_data !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: rd=%h fault=%b (esperado %h)", nome, read_data, fault, esperado);
            end
        end
    endtask

    initial begin
        instr = 32'h00000013; base_addr = 32'h00002000; store_val = 32'b0;

        faz_store(3'b010, 32'h2000, 12'd0, 32'h11223344, 1'b0, "sw 0x2000");
        verifica_load(3'b100, 32'h2000, 12'd0, 32'h00000044, "lbu +0 = 0x44");
        verifica_load(3'b100, 32'h2000, 12'd1, 32'h00000033, "lbu +1 = 0x33");
        verifica_load(3'b100, 32'h2000, 12'd2, 32'h00000022, "lbu +2 = 0x22");
        verifica_load(3'b100, 32'h2000, 12'd3, 32'h00000011, "lbu +3 = 0x11");

        faz_store(3'b000, 32'h2000, 12'd4, 32'h00000080, 1'b0, "sb 0x2004");
        verifica_load(3'b000, 32'h2000, 12'd4, -32'd128,       "lb = -128");
        verifica_load(3'b100, 32'h2000, 12'd4, 32'd128,        "lbu = 128");

        faz_store(3'b001, 32'h2000, 12'd8, 32'h00008001, 1'b0, "sh 0x2008");
        verifica_load(3'b001, 32'h2000, 12'd8, -32'd32767,     "lh = -32767");
        verifica_load(3'b101, 32'h2000, 12'd8, 32'd32769,      "lhu = 32769");

        faz_store(3'b010, 32'h4000, 12'd0, 32'hDEADBEEF, 1'b1, "sw fault 0x4000");
        faz_store(3'b010, 32'h2000, 12'd2, 32'hDEADBEEF, 1'b1, "sw fault 0x2002");

        verifica_load(3'b010, 32'h2000, 12'd0, 32'h11223344, "lw 0x2000 intacto");

        if (erros == 0)
            $display("TESTE OK: tb_int_memoria (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_int_memoria (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
