`timescale 1ns/1ps

module tb_dmem;
    reg         clk = 0;
    reg         re, we;
    reg  [2:0]  funct3;
    reg  [31:0] a, wd;
    wire [31:0] rd;
    wire        fault;

    integer erros = 0;
    integer testes = 0;

    dmem dut (.clk(clk), .re(re), .we(we), .funct3(funct3), .a(a), .wd(wd), .rd(rd), .fault(fault));

    always #5 clk = ~clk;

    task escreve;
        input [2:0]  f3;
        input [31:0] addr_val, data_val;
        begin
            @(negedge clk);
            re = 0; we = 1; funct3 = f3; a = addr_val; wd = data_val;
            @(posedge clk);
            @(negedge clk);
            we = 0;
        end
    endtask

    task verifica_leitura;
        input [2:0]  f3;
        input [31:0] addr_val, esperado;
        input        exp_fault;
        input [8*32-1:0] nome;
        begin
            re = 1; we = 0; funct3 = f3; a = addr_val;
            #1;
            testes = testes + 1;
            if (fault !== exp_fault || (!exp_fault && rd !== esperado)) begin
                erros = erros + 1;
                $display("ERRO %0s: f3=%b addr=%h -> rd=%h fault=%b (exp rd=%h fault=%b)",
                         nome, f3, addr_val, rd, fault, esperado, exp_fault);
            end
            re = 0;
        end
    endtask

    task verifica_fault_escrita;
        input [2:0]  f3;
        input [31:0] addr_val, data_val;
        input [8*32-1:0] nome;
        begin
            re = 0; we = 1; funct3 = f3; a = addr_val; wd = data_val;
            #1;
            testes = testes + 1;
            if (fault !== 1'b1) begin
                erros = erros + 1;
                $display("ERRO %0s: esperado fault=1 em addr=%h f3=%b", nome, addr_val, f3);
            end
            @(posedge clk);
            @(negedge clk);
            we = 0;
        end
    endtask

    initial begin
        re = 0; we = 0; funct3 = 3'b010; a = 0; wd = 0;

        escreve(3'b010, 32'h00002000, 32'h11223344);
        verifica_leitura(3'b010, 32'h00002000, 32'h11223344, 1'b0, "lw 0x2000");
        verifica_leitura(3'b100, 32'h00002000, 32'h00000044, 1'b0, "lbu offset 0");
        verifica_leitura(3'b100, 32'h00002001, 32'h00000033, 1'b0, "lbu offset 1");
        verifica_leitura(3'b100, 32'h00002002, 32'h00000022, 1'b0, "lbu offset 2");
        verifica_leitura(3'b100, 32'h00002003, 32'h00000011, 1'b0, "lbu offset 3");
        verifica_leitura(3'b101, 32'h00002000, 32'h00003344, 1'b0, "lhu offset 0");
        verifica_leitura(3'b101, 32'h00002002, 32'h00001122, 1'b0, "lhu offset 2");

        escreve(3'b000, 32'h00002001, 32'h00000080);
        verifica_leitura(3'b010, 32'h00002000, 32'h11228044, 1'b0, "lw apos sb offset 1");
        verifica_leitura(3'b000, 32'h00002001, 32'hFFFFFF80, 1'b0, "lb negativo (-128)");
        verifica_leitura(3'b100, 32'h00002001, 32'h00000080, 1'b0, "lbu positivo (128)");

        escreve(3'b000, 32'h00002003, 32'h000000AA);
        verifica_leitura(3'b010, 32'h00002000, 32'hAA228044, 1'b0, "lw apos sb offset 3");

        escreve(3'b001, 32'h00002004, 32'h00008001);
        verifica_leitura(3'b001, 32'h00002004, 32'hFFFF8001, 1'b0, "lh negativo (-32767)");
        verifica_leitura(3'b101, 32'h00002004, 32'h00008001, 1'b0, "lhu positivo (32769)");
        escreve(3'b001, 32'h00002006, 32'h00007FCE);
        verifica_leitura(3'b010, 32'h00002004, 32'h7FCE8001, 1'b0, "lw apos sh offset 2");

        verifica_fault_escrita(3'b010, 32'h00004000, 32'h12345678, "sw fora faixa 0x4000");
        verifica_fault_escrita(3'b010, 32'h00002002, 32'hDEADBEEF, "sw desalinhado 0x2002");
        verifica_fault_escrita(3'b001, 32'h00002001, 32'h0000BEEF, "sh desalinhado 0x2001");
        verifica_leitura(3'b010, 32'h00004000, 32'h0, 1'b1, "lw fora faixa 0x4000");
        verifica_leitura(3'b010, 32'h00002002, 32'h0, 1'b1, "lw desalinhado 0x2002");
        verifica_leitura(3'b001, 32'h00002003, 32'h0, 1'b1, "lh desalinhado 0x2003");
        verifica_leitura(3'b101, 32'h00002001, 32'h0, 1'b1, "lhu desalinhado 0x2001");

        verifica_leitura(3'b010, 32'h00002000, 32'hAA228044, 1'b0, "fault nao corrompeu RAM");

        if (erros == 0)
            $display("TESTE OK: tb_dmem (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_dmem (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
