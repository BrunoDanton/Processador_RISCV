`timescale 1ns/1ps

module testbench;
    reg         clk;
    reg         reset;
    wire [31:0] WriteData, DataAdr;
    wire        MemWrite;

    top dut(clk, reset, WriteData, DataAdr, MemWrite);

    initial begin
        $dumpfile("sim/riscvtest.vcd");
        $dumpvars(0, testbench);

        reset <= 1;
        clk <= 0;
        #22;
        reset <= 0;
    end

    always #5 clk <= ~clk;

    always @(negedge clk) begin
        if (MemWrite) begin
            $display("MemWrite at time %0t: DataAdr = %0d (0x%h), WriteData = %0d (0x%h)",
                     $time, DataAdr, DataAdr, WriteData, WriteData);
        end
    end

    initial begin
        #5000;
        $display("\n========================================================");
        $display("\n");
        $display("  Fim do tempo de simulacao alcancado com sucesso.");
        $display("  Formas de onda gravadas em riscvtest.vcd.");
        $display("\n");
        $finish;
    end

endmodule
