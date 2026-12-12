module top #(parameter IMEM_FILE = "programas/riscvtest.txt")
           (input clk, reset,
            output [31:0] WriteData, DataAdr,
            output MemWrite);

    wire [31:0] PC, Instr, ReadData;
    wire [2:0] Funct3;
    wire MemRead, MemFault, Ecall, Ebreak;

    riscvsingle rvsingle(clk, reset, PC, Instr, MemRead, MemWrite, Funct3,
                         DataAdr, WriteData, ReadData, MemFault, Ecall, Ebreak);

    imem #(.INIT_FILE(IMEM_FILE)) imem(PC, Instr);

    dmem dmem(clk, MemRead, MemWrite, Funct3, DataAdr, WriteData, ReadData, MemFault);

endmodule
