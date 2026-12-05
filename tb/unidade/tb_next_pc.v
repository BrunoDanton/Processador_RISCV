`timescale 1ns/1ps

module tb_next_pc;
    reg  [31:0] pc, imm, alu_result;
    reg  [1:0]  pc_src;

    wire [31:0] pc_plus4, pc_target, pc_jalr, next_pc;

    integer erros = 0;
    integer testes = 0;

    adder      u_add4    (.a(pc), .b(32'd4), .y(pc_plus4));
    adder      u_addbr   (.a(pc), .b(imm),   .y(pc_target));
    assign     pc_jalr = {alu_result[31:1], 1'b0};
    mux3 #(32) u_pcmux   (.d0(pc_plus4), .d1(pc_target), .d2(pc_jalr), .s(pc_src), .y(next_pc));

    task verifica;
        input [31:0] v_pc, v_imm, v_alu;
        input [1:0]  v_src;
        input [31:0] exp_pc4, exp_next;
        input [8*32-1:0] nome;
        begin
            pc         = v_pc;
            imm        = v_imm;
            alu_result = v_alu;
            pc_src     = v_src;
            #1;
            testes = testes + 1;
            if (pc_plus4 !== exp_pc4 || next_pc !== exp_next) begin
                erros = erros + 1;
                $display("ERRO %0s: pc=%h imm=%h alu=%h src=%b -> next=%h (exp %h)",
                         nome, v_pc, v_imm, v_alu, v_src, next_pc, exp_next);
            end
        end
    endtask

    initial begin

        verifica(32'h00000000, 32'd16,  32'h00000100, 2'b00, 32'h00000004, 32'h00000004, "sequencial 0->4");
        verifica(32'h0000001C, -32'd8,  32'h00000100, 2'b00, 32'h00000020, 32'h00000020, "sequencial 1C->20");

        verifica(32'h00000010, 32'd24,  32'h00000000, 2'b01, 32'h00000014, 32'h00000028, "branch/jal frente");
        verifica(32'h00000020, -32'd12, 32'h00000000, 2'b01, 32'h00000024, 32'h00000014, "branch/jal tras");

        verifica(32'h00000040, 32'd0,   32'h00000104, 2'b10, 32'h00000044, 32'h00000104, "jalr par");
        verifica(32'h00000040, 32'd0,   32'h00000105, 2'b10, 32'h00000044, 32'h00000104, "jalr impar zera bit0");
        verifica(32'h00000040, 32'd0,   32'h00000011, 2'b10, 32'h00000044, 32'h00000010, "jalr 0x11 -> 0x10");

        if (erros == 0)
            $display("TESTE OK: tb_next_pc (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_next_pc (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
