/**
 * @module controller
 * @brief Unidade de Controle do processador RISC-V (RV32I completo).
 */
module controller(input  [31:0] Instr,
                  input         Zero,
                  input         LT,
                  input         LTU,
                  output [1:0]  ResultSrc,
                  output        MemRead,
                  output        MemWrite,
                  output [1:0]  PCSrc,
                  output [1:0]  ALUSrcA,
                  output        ALUSrcB,
                  output        RegWrite,
                  output [2:0]  ImmSrc,
                  output [3:0]  ALUControl,
                  output        Ecall,
                  output        Ebreak);

    wire [6:0] op       = Instr[6:0];
    wire [2:0] funct3   = Instr[14:12];
    wire       funct7b5 = Instr[30];

    wire [1:0] ALUOp;
    wire       Branch, Jump, Jalr, SystemOp;
    reg        BranchTaken;

    maindec md(op, ResultSrc, MemRead, MemWrite, Branch,
               ALUSrcA, ALUSrcB, RegWrite, Jump, Jalr, SystemOp,
               ImmSrc, ALUOp);
    aludec  ad(op[5], funct3, funct7b5, ALUOp, ALUControl);

    always @(*) begin
        case (funct3)
            3'b000:  BranchTaken = Zero;   // beq
            3'b001:  BranchTaken = ~Zero;  // bne
            3'b100:  BranchTaken = LT;     // blt
            3'b101:  BranchTaken = ~LT;    // bge
            3'b110:  BranchTaken = LTU;    // bltu
            3'b111:  BranchTaken = ~LTU;   // bgeu
            default: BranchTaken = 1'b0;
        endcase
    end

    // PCSrc: 2'b00 = PC+4, 2'b01 = PC+Imm (branch/jal), 2'b10 = (rs1+Imm)&~1 (jalr)
    assign PCSrc  = Jalr ? 2'b10 : (((Branch & BranchTaken) | Jump) ? 2'b01 : 2'b00);

    // Instrucoes de sistema
    assign Ecall  = SystemOp && (Instr == 32'h0000_0073);
    assign Ebreak = SystemOp && (Instr == 32'h0010_0073);
endmodule
