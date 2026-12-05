`timescale 1ns/1ps

module tb_extend;
    reg  [31:0] instr;
    reg  [2:0]  immsrc;
    wire [31:0] immext;

    integer erros = 0;
    integer testes = 0;

    extend dut (.instr(instr[31:7]), .immsrc(immsrc), .immext(immext));

    task verifica;
        input [31:0] inst_val;
        input [2:0]  src_val;
        input [31:0] esperado;
        input [8*32-1:0] nome;
        begin
            instr  = inst_val;
            immsrc = src_val;
            #1;
            testes = testes + 1;
            if (immext !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: instr=%h immsrc=%b -> %h (esperado %h)",
                         nome, inst_val, src_val, immext, esperado);
            end
        end
    endtask

    initial begin

        verifica(32'h00500093, 3'b000, 32'd5,          "I positivo (5)");

        verifica(32'hFFF00093, 3'b000, -32'd1,         "I negativo (-1)");

        verifica(32'h7FF00093, 3'b000, 32'd2047,       "I max (+2047)");

        verifica(32'h80000093, 3'b000, -32'd2048,      "I min (-2048)");

        verifica(32'h00112823, 3'b001, 32'd16,         "S positivo (+16)");

        verifica(32'hFE112E23, 3'b001, -32'd4,         "S negativo (-4)");

        verifica(32'h7E112FA3, 3'b001, 32'd2047,       "S max (+2047)");

        verifica(32'h80112023, 3'b001, -32'd2048,      "S min (-2048)");

        verifica(32'h00000463, 3'b010, 32'd8,          "B positivo (+8)");

        verifica(32'hFE000EE3, 3'b010, -32'd4,         "B negativo (-4)");

        verifica(32'h7E000FE3, 3'b010, 32'd4094,       "B max (+4094)");

        verifica(32'h80000063, 3'b010, -32'd4096,      "B min (-4096)");

        verifica(32'h010000EF, 3'b011, 32'd16,         "J positivo (+16)");

        verifica(32'hFFDFF0EF, 3'b011, -32'd4,         "J negativo (-4)");

        verifica(32'h7FFFF0EF, 3'b011, 32'd1048574,    "J max (+1048574)");

        verifica(32'h800000EF, 3'b011, -32'd1048576,   "J min (-1048576)");

        verifica(32'h000000B7, 3'b100, 32'h00000000,   "U zero");

        verifica(32'hABCDE0B7, 3'b100, 32'hABCDE000,   "U 0xABCDE");

        verifica(32'h7FFFF0B7, 3'b100, 32'h7FFFF000,   "U max pos");

        verifica(32'h800000B7, 3'b100, 32'h80000000,   "U min neg");

        if (erros == 0)
            $display("TESTE OK: tb_extend (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_extend (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
