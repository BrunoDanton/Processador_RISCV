`timescale 1ns/1ps

module tb_controller;
    reg  [31:0] Instr;
    reg         Zero, LT, LTU;
    wire [1:0]  ResultSrc, PCSrc, ALUSrcA;
    wire        MemRead, MemWrite, ALUSrcB, RegWrite;
    wire [2:0]  ImmSrc;
    wire [3:0]  ALUControl;
    wire        Ecall, Ebreak;

    integer erros = 0;
    integer testes = 0;

    controller dut (
        .Instr(Instr), .Zero(Zero), .LT(LT), .LTU(LTU),
        .ResultSrc(ResultSrc), .MemRead(MemRead), .MemWrite(MemWrite),
        .PCSrc(PCSrc), .ALUSrcA(ALUSrcA), .ALUSrcB(ALUSrcB),
        .RegWrite(RegWrite), .ImmSrc(ImmSrc), .ALUControl(ALUControl),
        .Ecall(Ecall), .Ebreak(Ebreak)
    );

    wire [18:0] atual = {RegWrite, MemRead, MemWrite, ResultSrc, PCSrc,
                         ALUSrcA, ALUSrcB, ImmSrc, ALUControl, Ecall, Ebreak};

    task verifica;
        input [31:0] inst_val;
        input        z, l, lu;
        input [18:0] esperado;
        input [8*24-1:0] nome;
        begin
            Instr = inst_val;
            Zero  = z;
            LT    = l;
            LTU   = lu;
            #1;
            testes = testes + 1;
            if (atual !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: instr=%h -> %b (esperado %b)", nome, inst_val, atual, esperado);
            end
        end
    endtask

    initial begin

        verifica(32'h002081B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_0000_0_0, "add");
        verifica(32'h402081B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_0001_0_0, "sub");
        verifica(32'h002091B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_0111_0_0, "sll");
        verifica(32'h0020A1B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_0101_0_0, "slt");
        verifica(32'h0020B1B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_0110_0_0, "sltu");
        verifica(32'h0020C1B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_0100_0_0, "xor");
        verifica(32'h0020D1B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_1000_0_0, "srl");
        verifica(32'h4020D1B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_1001_0_0, "sra");
        verifica(32'h0020E1B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_0011_0_0, "or");
        verifica(32'h0020F1B3, 0,0,0, 19'b1_0_0_00_00_00_0_000_0010_0_0, "and");

        verifica(32'h00508193, 0,0,0, 19'b1_0_0_00_00_00_1_000_0000_0_0, "addi");
        verifica(32'h40508193, 0,0,0, 19'b1_0_0_00_00_00_1_000_0000_0_0, "addi bit30=1");
        verifica(32'h0050A193, 0,0,0, 19'b1_0_0_00_00_00_1_000_0101_0_0, "slti");
        verifica(32'h0050B193, 0,0,0, 19'b1_0_0_00_00_00_1_000_0110_0_0, "sltiu");
        verifica(32'h0050C193, 0,0,0, 19'b1_0_0_00_00_00_1_000_0100_0_0, "xori");
        verifica(32'h0050E193, 0,0,0, 19'b1_0_0_00_00_00_1_000_0011_0_0, "ori");
        verifica(32'h0050F193, 0,0,0, 19'b1_0_0_00_00_00_1_000_0010_0_0, "andi");
        verifica(32'h00309193, 0,0,0, 19'b1_0_0_00_00_00_1_000_0111_0_0, "slli");
        verifica(32'h0030D193, 0,0,0, 19'b1_0_0_00_00_00_1_000_1000_0_0, "srli");
        verifica(32'h4030D193, 0,0,0, 19'b1_0_0_00_00_00_1_000_1001_0_0, "srai");

        verifica(32'h00010083, 0,0,0, 19'b1_1_0_01_00_00_1_000_0000_0_0, "lb");
        verifica(32'h00011083, 0,0,0, 19'b1_1_0_01_00_00_1_000_0000_0_0, "lh");
        verifica(32'h00012083, 0,0,0, 19'b1_1_0_01_00_00_1_000_0000_0_0, "lw");
        verifica(32'h00014083, 0,0,0, 19'b1_1_0_01_00_00_1_000_0000_0_0, "lbu");
        verifica(32'h00015083, 0,0,0, 19'b1_1_0_01_00_00_1_000_0000_0_0, "lhu");

        verifica(32'h00110023, 0,0,0, 19'b0_0_1_00_00_00_1_001_0000_0_0, "sb");
        verifica(32'h00111023, 0,0,0, 19'b0_0_1_00_00_00_1_001_0000_0_0, "sh");
        verifica(32'h00112023, 0,0,0, 19'b0_0_1_00_00_00_1_001_0000_0_0, "sw");

        verifica(32'h00208463, 1,0,0, 19'b0_0_0_00_01_00_0_010_0001_0_0, "beq tomado");
        verifica(32'h00208463, 0,0,0, 19'b0_0_0_00_00_00_0_010_0001_0_0, "beq nao tomado");
        verifica(32'h00209463, 0,0,0, 19'b0_0_0_00_01_00_0_010_0001_0_0, "bne tomado");
        verifica(32'h00209463, 1,0,0, 19'b0_0_0_00_00_00_0_010_0001_0_0, "bne nao tomado");
        verifica(32'h0020C463, 0,1,0, 19'b0_0_0_00_01_00_0_010_0001_0_0, "blt tomado");
        verifica(32'h0020C463, 0,0,0, 19'b0_0_0_00_00_00_0_010_0001_0_0, "blt nao tomado");
        verifica(32'h0020D463, 0,0,0, 19'b0_0_0_00_01_00_0_010_0001_0_0, "bge tomado");
        verifica(32'h0020D463, 0,1,0, 19'b0_0_0_00_00_00_0_010_0001_0_0, "bge nao tomado");
        verifica(32'h0020E463, 0,0,1, 19'b0_0_0_00_01_00_0_010_0001_0_0, "bltu tomado");
        verifica(32'h0020E463, 0,0,0, 19'b0_0_0_00_00_00_0_010_0001_0_0, "bltu nao tomado");
        verifica(32'h0020F463, 0,0,0, 19'b0_0_0_00_01_00_0_010_0001_0_0, "bgeu tomado");
        verifica(32'h0020F463, 0,0,1, 19'b0_0_0_00_00_00_0_010_0001_0_0, "bgeu nao tomado");

        verifica(32'h00002237, 0,0,0, 19'b1_0_0_00_00_10_1_100_0000_0_0, "lui");
        verifica(32'h00002217, 0,0,0, 19'b1_0_0_00_00_01_1_100_0000_0_0, "auipc");

        verifica(32'h008000EF, 0,0,0, 19'b1_0_0_10_01_00_0_011_0000_0_0, "jal");
        verifica(32'h00008067, 0,0,0, 19'b1_0_0_10_10_00_1_000_0000_0_0, "jalr");

        verifica(32'h0FF0000F, 0,0,0, 19'b0_0_0_00_00_00_0_000_0000_0_0, "fence");
        verifica(32'h00000073, 0,0,0, 19'b0_0_0_00_00_00_0_000_0000_1_0, "ecall");
        verifica(32'h00100073, 0,0,0, 19'b0_0_0_00_00_00_0_000_0000_0_1, "ebreak");

        verifica(32'h00000000, 0,0,0, 19'b0_0_0_00_00_00_0_000_0000_0_0, "invalida 0x00000000");
        verifica(32'hFFFFFFFF, 0,0,0, 19'b0_0_0_00_00_00_0_000_0000_0_0, "invalida 0xFFFFFFFF");
        verifica(32'h0000007F, 0,0,0, 19'b0_0_0_00_00_00_0_000_0000_0_0, "invalida opcode 7F");
        verifica(32'h00000055, 0,0,0, 19'b0_0_0_00_00_00_0_000_0000_0_0, "invalida opcode 55");
        verifica(32'h00200073, 0,0,0, 19'b0_0_0_00_00_00_0_000_0000_0_0, "system desconhecida");

        if (erros == 0)
            $display("TESTE OK: tb_controller (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_controller (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
