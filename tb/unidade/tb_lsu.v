`timescale 1ns/1ps

module tb_lsu;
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

    task verifica_load;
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

    task verifica_store_fault;
        input [2:0]  f3;
        input [31:0] addr_val;
        input        exp_fault;
        input [8*32-1:0] nome;
        begin
            re = 0; we = 1; funct3 = f3; a = addr_val; wd = 32'hAABBCCDD;
            #1;
            testes = testes + 1;
            if (fault !== exp_fault) begin
                erros = erros + 1;
                $display("ERRO %0s: f3=%b addr=%h -> fault=%b (exp %b)",
                         nome, f3, addr_val, fault, exp_fault);
            end
            we = 0;
        end
    endtask

    initial begin
        re = 0; we = 0; funct3 = 3'b010; a = 0; wd = 0;

        dut.RAM[32'h2000 >> 2] = 32'h8172F304;

        verifica_load(3'b000, 32'h2000, 32'h00000004, 1'b0, "lb off0 pos");
        verifica_load(3'b000, 32'h2001, 32'hFFFFFFF3, 1'b0, "lb off1 neg");
        verifica_load(3'b000, 32'h2002, 32'h00000072, 1'b0, "lb off2 pos");
        verifica_load(3'b000, 32'h2003, 32'hFFFFFF81, 1'b0, "lb off3 neg");

        verifica_load(3'b100, 32'h2000, 32'h00000004, 1'b0, "lbu off0");
        verifica_load(3'b100, 32'h2001, 32'h000000F3, 1'b0, "lbu off1");
        verifica_load(3'b100, 32'h2002, 32'h00000072, 1'b0, "lbu off2");
        verifica_load(3'b100, 32'h2003, 32'h00000081, 1'b0, "lbu off3");

        verifica_load(3'b001, 32'h2000, 32'hFFFFF304, 1'b0, "lh off0 neg");
        verifica_load(3'b001, 32'h2002, 32'hFFFF8172, 1'b0, "lh off2 neg");
        verifica_load(3'b101, 32'h2000, 32'h0000F304, 1'b0, "lhu off0");
        verifica_load(3'b101, 32'h2002, 32'h00008172, 1'b0, "lhu off2");

        verifica_load(3'b010, 32'h2000, 32'h8172F304, 1'b0, "lw off0");

        verifica_load(3'b001, 32'h2001, 32'h0, 1'b1, "lh off1 fault");
        verifica_load(3'b101, 32'h2003, 32'h0, 1'b1, "lhu off3 fault");
        verifica_load(3'b010, 32'h2001, 32'h0, 1'b1, "lw off1 fault");
        verifica_load(3'b010, 32'h2002, 32'h0, 1'b1, "lw off2 fault");
        verifica_load(3'b010, 32'h2003, 32'h0, 1'b1, "lw off3 fault");
        verifica_store_fault(3'b001, 32'h2001, 1'b1, "sh off1 fault");
        verifica_store_fault(3'b010, 32'h2002, 1'b1, "sw off2 fault");

        verifica_load(3'b000, 32'h4000, 32'h0, 1'b1, "lb 0x4000 fault");
        verifica_store_fault(3'b000, 32'h4000, 1'b1, "sb 0x4000 fault");
        verifica_store_fault(3'b010, 32'h4000, 1'b1, "sw 0x4000 fault");

        verifica_store_fault(3'b000, 32'h3FFF, 1'b0, "sb 0x3FFF ok");
        verifica_store_fault(3'b001, 32'h3FFE, 1'b0, "sh 0x3FFE ok");
        verifica_store_fault(3'b010, 32'h3FFC, 1'b0, "sw 0x3FFC ok");

        if (erros == 0)
            $display("TESTE OK: tb_lsu (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_lsu (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
