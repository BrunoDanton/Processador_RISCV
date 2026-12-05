/**
 * @module riscvsingle
 * @brief Nucleo de Processador RISC-V de ciclo unico (RV32I completo - 40 instrucoes).
 */
module riscvsingle(input         clk, reset,
                   output [31:0] PC,
                   input  [31:0] Instr,
                   output        MemRead,
                   output        MemWrite,
                   output [2:0]  Funct3,
                   output [31:0] ALUResult, WriteData,
                   input  [31:0] ReadData,
                   input         MemFault,
                   output        Ecall,
                   output        Ebreak);

    wire [1:0] ResultSrc, PCSrc, ALUSrcA;
    wire       ALUSrcB, RegWrite, Zero, LT, LTU;
    wire       MemWriteCtrl;
    wire [2:0] ImmSrc;
    wire [3:0] ALUControl;

    wire RegWriteEff = RegWrite & ~MemFault;
    wire PCEnable    = ~(Ebreak | MemFault);

    assign MemWrite = MemWriteCtrl;
    assign Funct3   = Instr[14:12];

    controller c(Instr, Zero, LT, LTU,
                 ResultSrc, MemRead, MemWriteCtrl, PCSrc,
                 ALUSrcA, ALUSrcB, RegWrite,
                 ImmSrc, ALUControl, Ecall, Ebreak);

    datapath dp(clk, reset, PCEnable, ResultSrc, PCSrc,
                ALUSrcA, ALUSrcB, RegWriteEff,
                ImmSrc, ALUControl,
                Zero, LT, LTU, PC, Instr,
                ALUResult, WriteData, ReadData);
endmodule
