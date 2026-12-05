`timescale 1ns/1ps

module tb_int_busca;
    reg         clk = 0;
    reg         reset;
    reg  [31:0] op_a, op_b;

    wire [31:0] pc, instr, imm_ext, pc_plus4, pc_target, pc_next, alu_res;
    wire [1:0]  result_src, pc_src, alu_src_a;
    wire        mem_read, mem_write, alu_src_b, reg_write;
    wire [2:0]  imm_src;
    wire [3:0]  alu_ctrl;
    wire        zero, lt, ltu, ecall, ebreak;

    integer erros = 0;
    integer testes = 0;

    flopenr #(32) u_pc    (.clk(clk), .reset(reset), .en(1'b1), .d(pc_next), .q(pc));
    imem #(.INIT_FILE("")) u_imem (.a(pc), .rd(instr));
    extend        u_ext   (.instr(instr[31:7]), .immsrc(imm_src), .immext(imm_ext));
    adder         u_add4  (.a(pc), .b(32'd4), .y(pc_plus4));
    adder         u_addbr (.a(pc), .b(imm_ext), .y(pc_target));

    wire [31:0] src_b = alu_src_b ? imm_ext : op_b;
    alu u_alu (.a(op_a), .b(src_b), .alucontrol(alu_ctrl), .result(alu_res), .zero(zero), .lt(lt), .ltu(ltu));

    controller u_ctrl (
        .Instr(instr), .Zero(zero), .LT(lt), .LTU(ltu),
        .ResultSrc(result_src), .MemRead(mem_read), .MemWrite(mem_write),
        .PCSrc(pc_src), .ALUSrcA(alu_src_a), .ALUSrcB(alu_src_b),
        .RegWrite(reg_write), .ImmSrc(imm_src), .ALUControl(alu_ctrl),
        .Ecall(ecall), .Ebreak(ebreak)
    );

    mux3 #(32) u_pcmux (.d0(pc_plus4), .d1(pc_target), .d2({alu_res[31:1], 1'b0}), .s(pc_src), .y(pc_next));

    always #5 clk = ~clk;

    task verifica_pc;
        input [31:0] exp_pc, exp_instr;
        input [8*32-1:0] nome;
        begin
            #1;
            testes = testes + 1;
            if (pc !== exp_pc || instr !== exp_instr) begin
                erros = erros + 1;
                $display("ERRO %0s: PC=%h instr=%h (exp PC=%h instr=%h)",
                         nome, pc, instr, exp_pc, exp_instr);
            end
        end
    endtask

    initial begin

        u_imem.RAM[0] = 32'h00000013;
        u_imem.RAM[1] = 32'h00208463;
        u_imem.RAM[2] = 32'h00100013;
        u_imem.RAM[3] = 32'h008000EF;
        u_imem.RAM[4] = 32'h00008067;
        u_imem.RAM[5] = 32'hFE209EE3;
        u_imem.RAM[8] = 32'h00200013;

        op_a = 32'd5; op_b = 32'd5;
        reset = 1'b1; #2; reset = 1'b0;

        verifica_pc(32'h00000000, 32'h00000013, "reset PC=0x00");
        @(posedge clk);

        verifica_pc(32'h00000004, 32'h00208463, "sequencial PC=0x04");
        @(posedge clk);

        verifica_pc(32'h0000000C, 32'h008000EF, "branch frente -> 0x0C");
        @(posedge clk);

        @(negedge clk);
        op_a = 32'd1; op_b = 32'd2;
        verifica_pc(32'h00000014, 32'hFE209EE3, "jal -> 0x14");
        @(posedge clk);

        @(negedge clk);
        op_a = 32'h00000021; op_b = 32'd0;
        verifica_pc(32'h00000010, 32'h00008067, "branch tras -> 0x10");
        @(posedge clk);

        verifica_pc(32'h00000020, 32'h00200013, "jalr impar -> 0x20");

        if (erros == 0)
            $display("TESTE OK: tb_int_busca (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_int_busca (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
