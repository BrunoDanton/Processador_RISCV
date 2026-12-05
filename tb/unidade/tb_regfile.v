`timescale 1ns/1ps

module tb_regfile;
    reg         clk = 0;
    reg         we3;
    reg  [4:0]  a1, a2, a3;
    reg  [31:0] wd3;
    wire [31:0] rd1, rd2;

    integer erros = 0;
    integer testes = 0;
    integer i;

    regfile dut (.clk(clk), .we3(we3), .a1(a1), .a2(a2), .a3(a3), .wd3(wd3), .rd1(rd1), .rd2(rd2));

    always #5 clk = ~clk;

    task verifica;
        input [31:0] val, esperado;
        input [8*32-1:0] nome;
        begin
            testes = testes + 1;
            if (val !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: obtido=%h (esperado %h)", nome, val, esperado);
            end
        end
    endtask

    initial begin
        we3 = 0; a1 = 0; a2 = 0; a3 = 0; wd3 = 0;
        #1;

        for (i = 0; i < 32; i = i + 1) begin
            a1 = i[4:0];
            #1;
            verifica(rd1, 32'h00000000, "inicial zero");
        end

        for (i = 1; i < 32; i = i + 1) begin
            @(negedge clk);
            we3 = 1;
            a3  = i[4:0];
            wd3 = 32'hA5000000 | (i * 32'h00010001);
            @(posedge clk);
        end
        @(negedge clk);
        we3 = 0;

        for (i = 1; i < 32; i = i + 1) begin
            a1 = i[4:0];
            a2 = (32 - i);
            #1;
            verifica(rd1, 32'hA5000000 | (i * 32'h00010001), "leitura rd1");
            if (32 - i != 0)
                verifica(rd2, 32'hA5000000 | ((32 - i) * 32'h00010001), "leitura rd2");
        end

        @(negedge clk);
        we3 = 1; a3 = 5'd0; wd3 = 32'hDEADBEEF;
        @(posedge clk);
        #1;
        a1 = 5'd0; a2 = 5'd0;
        #1;
        verifica(rd1, 32'h00000000, "x0 sempre zero (rd1)");
        verifica(rd2, 32'h00000000, "x0 sempre zero (rd2)");

        @(negedge clk);
        we3 = 0; a3 = 5'd5; wd3 = 32'h12345678;
        @(posedge clk);
        #1;
        a1 = 5'd5;
        #1;
        verifica(rd1, 32'hA5050005, "we=0 preserva valor");

        @(negedge clk);
        a1  = 5'd10;
        we3 = 1; a3 = 5'd10; wd3 = 32'hCAFEBABE;
        #1;
        verifica(rd1, 32'hA50A000A, "antes da borda");
        @(posedge clk);
        #1;
        verifica(rd1, 32'hCAFEBABE, "depois da borda");

        if (erros == 0)
            $display("TESTE OK: tb_regfile (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_regfile (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
