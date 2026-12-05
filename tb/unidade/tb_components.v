`timescale 1ns/1ps

module tb_components;
    reg         clk = 0;
    reg         reset, en;
    reg  [31:0] add_a, add_b;
    wire [31:0] add_y;

    reg  [31:0] d0, d1, d2;
    reg         s2;
    reg  [1:0]  s3;
    wire [31:0] y2, y3;

    reg  [31:0] ff_d;
    wire [31:0] ff_q, ffen_q;

    integer erros = 0;
    integer testes = 0;

    adder         u_adder  (.a(add_a), .b(add_b), .y(add_y));
    mux2 #(32)    u_mux2   (.d0(d0), .d1(d1), .s(s2), .y(y2));
    mux3 #(32)    u_mux3   (.d0(d0), .d1(d1), .d2(d2), .s(s3), .y(y3));
    flopr #(32)   u_flopr  (.clk(clk), .reset(reset), .d(ff_d), .q(ff_q));
    flopenr #(32) u_flopenr(.clk(clk), .reset(reset), .en(en), .d(ff_d), .q(ffen_q));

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

        add_a = 32'h00000000; add_b = 32'd4;         #1; verifica(add_y, 32'h00000004, "adder 0+4");
        add_a = 32'h00000010; add_b = -32'd4;        #1; verifica(add_y, 32'h0000000C, "adder 16-4");
        add_a = 32'hFFFFFFFF; add_b = 32'd1;         #1; verifica(add_y, 32'h00000000, "adder wrap");

        d0 = 32'h11111111; d1 = 32'h22222222; d2 = 32'h33333333;
        s2 = 1'b0; #1; verifica(y2, 32'h11111111, "mux2 s=0");
        s2 = 1'b1; #1; verifica(y2, 32'h22222222, "mux2 s=1");

        s3 = 2'b00; #1; verifica(y3, 32'h11111111, "mux3 s=00");
        s3 = 2'b01; #1; verifica(y3, 32'h22222222, "mux3 s=01");
        s3 = 2'b10; #1; verifica(y3, 32'h33333333, "mux3 s=10");

        reset = 1; en = 0; ff_d = 32'hCAFEBABE;
        #2;
        verifica(ff_q,   32'h00000000, "flopr reset");
        verifica(ffen_q, 32'h00000000, "flopenr reset");

        @(negedge clk);
        reset = 0; en = 1; ff_d = 32'h00000040;
        @(posedge clk); #1;
        verifica(ff_q,   32'h00000040, "flopr carga");
        verifica(ffen_q, 32'h00000040, "flopenr carga en=1");

        @(negedge clk);
        en = 0; ff_d = 32'h00000080;
        @(posedge clk); #1;
        verifica(ff_q,   32'h00000080, "flopr atualiza");
        verifica(ffen_q, 32'h00000040, "flopenr retem en=0");

        if (erros == 0)
            $display("TESTE OK: tb_components (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_components (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
