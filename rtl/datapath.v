/**
 * @module datapath
 * @brief Caminho de Dados (Datapath) do processador RISC-V de ciclo unico (RV32I completo).
 */
module datapath(input         clk, reset,
                input         PCEnable,
                input  [1:0]  ResultSrc,
                input  [1:0]  PCSrc,
                input  [1:0]  ALUSrcA,
                input         ALUSrcB,
                input         RegWrite,
                input  [2:0]  ImmSrc,
                input  [3:0]  ALUControl,
                output        Zero,
                output        LT,
                output        LTU,
                output [31:0] PC,
                input  [31:0] Instr,
                output [31:0] ALUResult, WriteData,
                input  [31:0] ReadData);

    wire [31:0] PCNext, PCPlus4, PCTarget, PCJalr;
    wire [31:0] ImmExt;
    wire [31:0] RD1, SrcA, SrcB;
    wire [31:0] Result;

    // Logica de proximo PC
    flopenr #(32) pcreg(clk, reset, PCEnable, PCNext, PC);
    adder         pcadd4(PC, 32'd4, PCPlus4);
    adder         pcaddbranch(PC, ImmExt, PCTarget);
    assign PCJalr = {ALUResult[31:1], 1'b0}; // jalr zera o bit 0
    mux3 #(32)    pcmux(PCPlus4, PCTarget, PCJalr, PCSrc, PCNext);

    // Banco de registradores e gerador de imediatos
    regfile       rf(clk, RegWrite, Instr[19:15], Instr[24:20],
                     Instr[11:7], Result, RD1, WriteData);
    extend        ext(Instr[31:7], ImmSrc, ImmExt);

    // Logica da ALU (SrcA: rs1, PC ou 0; SrcB: rs2 ou ImmExt)
    mux3 #(32)    srcamux(RD1, PC, 32'b0, ALUSrcA, SrcA);
    mux2 #(32)    srcbmux(WriteData, ImmExt, ALUSrcB, SrcB);
    alu           alu(SrcA, SrcB, ALUControl, ALUResult, Zero, LT, LTU);
    mux3 #(32)    resultmux(ALUResult, ReadData, PCPlus4, ResultSrc, Result);

endmodule
