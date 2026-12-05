`timescale 1ns/1ps

module tb_int_regfile_alu;
    reg         clk = 0;
    reg         we3;
    reg  [4:0]  rs1, rs2, rd;
    reg  [3:0]  alucontrol;
    reg         use_ext_wd;
    reg  [31:0] ext_wd;

    wire [31:0] rd1, rd2, alu_res;
    wire        zero, lt, ltu;
    wire [31:0] wd3 = use_ext_wd ? ext_wd : alu_res;

    integer erros = 0;
    integer testes = 0;

    regfile u_rf (
        .clk(clk), .we3(we3), .a1(rs1), .a2(rs2), .a3(rd),
        .wd3(wd3), .rd1(rd1), .rd2(rd2)
    );

    alu u_alu (
        .a(rd1), .b(rd2), .alucontrol(alucontrol),
        .result(alu_res), .zero(zero), .lt(lt), .ltu(ltu)
    );

    always #5 clk = ~clk;

    task carrega_reg;
        input [4:0]  r;
        input [31:0] val;
        begin
            @(negedge clk);
            use_ext_wd = 1'b1; ext_wd = val;
            we3 = 1'b1; rd = r;
            @(posedge clk);
            @(negedge clk);
            we3 = 1'b0; use_ext_wd = 1'b0;
        end
    endtask

    task exec_r;
        input [3:0] op;
        input [4:0] r_dest, r_s1, r_s2;
        begin
            @(negedge clk);
            use_ext_wd = 1'b0;
            alucontrol = op;
            rs1 = r_s1; rs2 = r_s2; rd = r_dest; we3 = 1'b1;
            @(posedge clk);
            @(negedge clk);
            we3 = 1'b0;
        end
    endtask

    task verifica_reg;
        input [4:0]  r;
        input [31:0] esperado;
        input [8*32-1:0] nome;
        begin
            rs1 = r;
            #1;
            testes = testes + 1;
            if (rd1 !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: x%0d=%h (esperado %h)", nome, r, rd1, esperado);
            end
        end
    endtask

    initial begin
        we3 = 0; rs1 = 0; rs2 = 0; rd = 0; alucontrol = 0; use_ext_wd = 0; ext_wd = 0;

        carrega_reg(5'd1, -32'd7);
        carrega_reg(5'd2, 32'd3);

        exec_r(4'b0000, 5'd3, 5'd1, 5'd2);
        verifica_reg(5'd3, -32'd4, "add x3 = x1 + x2");

        exec_r(4'b0001, 5'd4, 5'd3, 5'd1);
        verifica_reg(5'd4, 32'd3, "sub x4 = x3 - x1");

        exec_r(4'b0111, 5'd5, 5'd4, 5'd2);
        verifica_reg(5'd5, 32'd24, "sll x5 = x4 << x2");

        exec_r(4'b1001, 5'd6, 5'd1, 5'd2);
        verifica_reg(5'd6, -32'd1, "sra x6 = x1 >>> x2");

        exec_r(4'b0000, 5'd7, 5'd6, 5'd5);
        verifica_reg(5'd7, 32'd23, "add encadeado x7 = 23");

        if (erros == 0)
            $display("TESTE OK: tb_int_regfile_alu (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_int_regfile_alu (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
