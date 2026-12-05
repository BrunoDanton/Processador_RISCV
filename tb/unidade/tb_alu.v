`timescale 1ns/1ps

module tb_alu;
    reg  [31:0] a, b;
    reg  [3:0]  op;
    wire [31:0] result;
    wire        zero, lt, ltu;

    integer erros = 0;
    integer testes = 0;
    integer i, k;
    reg [31:0] exp_res;

    alu dut (.a(a), .b(b), .alucontrol(op), .result(result), .zero(zero), .lt(lt), .ltu(ltu));

    task verifica;
        input [31:0] esperado;
        input [8*32-1:0] nome;
        reg exp_zero, exp_lt, exp_ltu;
        begin
            #1;
            testes = testes + 1;
            exp_zero = (esperado == 32'b0);
            exp_lt   = ($signed(a) < $signed(b));
            exp_ltu  = (a < b);
            if (result !== esperado || zero !== exp_zero || lt !== exp_lt || ltu !== exp_ltu) begin
                erros = erros + 1;
                $display("ERRO %0s: a=%h b=%h op=%0d -> res=%h(exp %h) z=%b lt=%b ltu=%b",
                         nome, a, b, op, result, esperado, zero, lt, ltu);
            end
        end
    endtask

    initial begin

        op = 4'b0000;
        a = 32'h00000000; b = 32'h00000000; verifica(32'h00000000, "add 0+0");
        a = 32'h7FFFFFFF; b = 32'h00000001; verifica(32'h80000000, "add max+1");
        a = 32'h80000000; b = 32'h80000000; verifica(32'h00000000, "add overflow");
        a = 32'hFFFFFFFF; b = 32'h00000001; verifica(32'h00000000, "add -1+1");

        op = 4'b0001;
        a = 32'h00000005; b = 32'h00000005; verifica(32'h00000000, "sub igual");
        a = 32'h00000000; b = 32'h00000001; verifica(32'hFFFFFFFF, "sub 0-1");
        a = 32'h80000000; b = 32'h00000001; verifica(32'h7FFFFFFF, "sub min-1");

        op = 4'b0010; a = 32'hFFFFFFF9; b = 32'h00000003; verifica(32'h00000001, "and");
        op = 4'b0011; a = 32'hFFFFFFF9; b = 32'h00000003; verifica(32'hFFFFFFFB, "or");
        op = 4'b0100; a = 32'hFFFFFFF9; b = 32'h00000003; verifica(32'hFFFFFFFA, "xor");

        op = 4'b0101;
        a = 32'hFFFFFFFF; b = 32'h00000001; verifica(32'd1, "slt -1 < 1");
        a = 32'h00000001; b = 32'hFFFFFFFF; verifica(32'd0, "slt 1 < -1");
        a = 32'h80000000; b = 32'h7FFFFFFF; verifica(32'd1, "slt min < max");
        a = 32'h00000005; b = 32'h00000005; verifica(32'd0, "slt igual");

        op = 4'b0110;
        a = 32'hFFFFFFFF; b = 32'h00000001; verifica(32'd0, "sltu maxu < 1");
        a = 32'h00000001; b = 32'hFFFFFFFF; verifica(32'd1, "sltu 1 < maxu");
        a = 32'h7FFFFFFF; b = 32'h80000000; verifica(32'd1, "sltu 7fff < 8000");

        op = 4'b0111;
        a = 32'h00000003; b = 32'd0;  verifica(32'h00000003, "sll 0");
        a = 32'h00000001; b = 32'd31; verifica(32'h80000000, "sll 31");
        a = 32'h00000003; b = 32'd35; verifica(32'h00000018, "sll 35 (mask 5b)");

        op = 4'b1000;
        a = 32'h80000000; b = 32'd0;  verifica(32'h80000000, "srl 0");
        a = 32'h80000000; b = 32'd31; verifica(32'h00000001, "srl 31");
        a = 32'hFFFFFFF9; b = 32'd35; verifica(32'h1FFFFFFF, "srl 35 (mask 5b)");

        op = 4'b1001;
        a = 32'h80000000; b = 32'd0;  verifica(32'h80000000, "sra 0");
        a = 32'h80000000; b = 32'd31; verifica(32'hFFFFFFFF, "sra 31 neg");
        a = 32'h7FFFFFFF; b = 32'd31; verifica(32'h00000000, "sra 31 pos");
        a = 32'hFFFFFFF9; b = 32'd35; verifica(32'hFFFFFFFF, "sra 35 neg");

        for (k = 0; k < 10; k = k + 1) begin
            op = k[3:0];
            for (i = 0; i < 1000; i = i + 1) begin
                a = $urandom;
                b = $urandom;
                case (op)
                    4'b0000: exp_res = a + b;
                    4'b0001: exp_res = a - b;
                    4'b0010: exp_res = a & b;
                    4'b0011: exp_res = a | b;
                    4'b0100: exp_res = a ^ b;
                    4'b0101: exp_res = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
                    4'b0110: exp_res = (a < b) ? 32'd1 : 32'd0;
                    4'b0111: exp_res = a << b[4:0];
                    4'b1000: exp_res = a >> b[4:0];
                    4'b1001: exp_res = $signed(a) >>> b[4:0];
                    default: exp_res = 32'b0;
                endcase
                verifica(exp_res, "aleatorio");
            end
        end

        if (erros == 0)
            $display("TESTE OK: tb_alu (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_alu (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
