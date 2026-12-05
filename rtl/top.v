/**
 * @module top
 * @brief Modulo de nivel superior (Top-Level) do sistema computacional RISC-V.
 */
module top #(parameter IMEM_FILE = "programas/riscvtest.txt")
           (input         clk, reset,
            output [31:0] WriteData, DataAdr,
            output        MemWrite);

    wire [31:0] PC, Instr, ReadData;
    wire [2:0]  Funct3;
    wire        MemRead, MemFault, Ecall, Ebreak;

    // Instancia o processador RISC-V de ciclo unico
    riscvsingle rvsingle(clk, reset, PC, Instr, MemRead, MemWrite, Funct3,
                         DataAdr, WriteData, ReadData, MemFault, Ecall, Ebreak);

    // Memoria de instrucoes
    imem #(.INIT_FILE(IMEM_FILE)) imem(PC, Instr);

    // Memoria de dados
    dmem dmem(clk, MemRead, MemWrite, Funct3, DataAdr, WriteData, ReadData, MemFault);

endmodule
