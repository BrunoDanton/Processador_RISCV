/**
 * @module maindec
 * @brief Decodificador Principal de Instrucoes (Main Decoder) para RV32I completo.
 */
module maindec(input  [6:0] op,
               output [1:0] ResultSrc,
               output       MemRead,
               output       MemWrite,
               output       Branch,
               output [1:0] ALUSrcA,
               output       ALUSrcB,
               output       RegWrite,
               output       Jump,
               output       Jalr,
               output       SystemOp,
               output [2:0] ImmSrc,
               output [1:0] ALUOp);

    reg [16:0] controls;

    assign {RegWrite, ImmSrc, ALUSrcA, ALUSrcB, MemRead, MemWrite,
            ResultSrc, Branch, ALUOp, Jump, Jalr, SystemOp} = controls;

    always @(*) begin
        case(op)
            //          RW_Imm_ASrcA_B_MR_MW_Res_Br_ALUOp_J_JR_Sys
            7'b0000011: controls = 17'b1_000_00_1_1_0_01_0_00_0_0_0; // loads (lb, lh, lw, lbu, lhu)
            7'b0100011: controls = 17'b0_001_00_1_0_1_00_0_00_0_0_0; // stores (sb, sh, sw)
            7'b0110011: controls = 17'b1_000_00_0_0_0_00_0_10_0_0_0; // R-type ALU
            7'b0010011: controls = 17'b1_000_00_1_0_0_00_0_10_0_0_0; // I-type ALU
            7'b1100011: controls = 17'b0_010_00_0_0_0_00_1_01_0_0_0; // B-type branches
            7'b1101111: controls = 17'b1_011_00_0_0_0_10_0_00_1_0_0; // jal
            7'b1100111: controls = 17'b1_000_00_1_0_0_10_0_00_0_1_0; // jalr
            7'b0110111: controls = 17'b1_100_10_1_0_0_00_0_00_0_0_0; // lui   (0 + immU)
            7'b0010111: controls = 17'b1_100_01_1_0_0_00_0_00_0_0_0; // auipc (PC + immU)
            7'b0001111: controls = 17'b0_000_00_0_0_0_00_0_00_0_0_0; // fence (NOP no ciclo unico)
            7'b1110011: controls = 17'b0_000_00_0_0_0_00_0_00_0_0_1; // system (ecall, ebreak)
            default:    controls = 17'b0_000_00_0_0_0_00_0_00_0_0_0; // NOP seguro
        endcase
    end
endmodule
