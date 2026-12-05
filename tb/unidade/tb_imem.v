`timescale 1ns/1ps

module tb_imem;
    reg  [31:0] a;
    wire [31:0] rd;

    integer erros = 0;
    integer testes = 0;

    imem #(.INIT_FILE("")) dut (.a(a), .rd(rd));

    task verifica;
        input [31:0] addr_val, esperado;
        input [8*32-1:0] nome;
        begin
            a = addr_val;
            #1;
            testes = testes + 1;
            if (rd !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h -> %h (esperado %h)", nome, addr_val, rd, esperado);
            end
        end
    endtask

    initial begin

        dut.RAM[0]    = 32'h00500093;
        dut.RAM[1]    = 32'h00A00113;
        dut.RAM[2]    = 32'h002081B3;
        dut.RAM[2047] = 32'hDEADBEEF;

        verifica(32'h00000000, 32'h00500093, "addr 0x0000");
        verifica(32'h00000004, 32'h00A00113, "addr 0x0004");
        verifica(32'h00000008, 32'h002081B3, "addr 0x0008");
        verifica(32'h0000000C, 32'h00000000, "addr nao carregado (zero)");
        verifica(32'h00001FFC, 32'hDEADBEEF, "ultima palavra 0x1FFC");

        verifica(32'h00002000, 32'h00000000, "fora da faixa 0x2000");
        verifica(32'h00004000, 32'h00000000, "fora da faixa 0x4000");
        verifica(32'hFFFF0000, 32'h00000000, "fora da faixa 0xFFFF0000");

        if (erros == 0)
            $display("TESTE OK: tb_imem (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_imem (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
