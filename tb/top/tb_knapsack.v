`timescale 1ns/1ps

module tb_knapsack;
    reg         clk;
    reg         reset;
    wire [31:0] WriteData, DataAdr;
    wire        MemWrite;

    top #(.IMEM_FILE("programas/riscvtest.txt")) dut(clk, reset, WriteData, DataAdr, MemWrite);

    integer fd;
    integer r, val;
    reg [1023:0] input_file;
    reg          running;
    reg [31:0]   a0, a7;
    integer      cycle;

    initial begin
        if ($value$plusargs("INPUT=%s", input_file)) begin
            fd = $fopen(input_file, "r");
            if (fd == 0) begin
                $display("ERRO: nao foi possivel abrir o arquivo %0s", input_file);
                $finish;
            end
        end else begin

            fd = 32'h8000_0000;
        end

        clk   = 1'b0;
        reset = 1'b1;
        #5;
        reset = 1'b0;
        #5;

        running = 1'b1;
        for (cycle = 0; cycle < 1000000 && running; cycle = cycle + 1) begin
            #1;
            if (dut.Instr === 32'h00000000) begin
                running = 1'b0;
            end else if (dut.MemFault) begin
                $display("\nERRO: acesso invalido a memoria em PC=0x%08h (addr=0x%08h)",
                         dut.PC, DataAdr);
                running = 1'b0;
            end else if (dut.Ebreak) begin
                running = 1'b0;
            end else if (dut.Ecall) begin
                a0 = dut.rvsingle.dp.rf.rf[10];
                a7 = dut.rvsingle.dp.rf.rf[17];
                if (a7 == 32'd1) begin
                    $write("%0d", $signed(a0));
                end else if (a7 == 32'd5) begin
                    r = $fscanf(fd, "%d", val);
                    if (r != 1) begin
                        $display("\nERRO: fim inesperado da entrada (ecall 5)");
                        running = 1'b0;
                    end else begin
                        dut.rvsingle.dp.rf.rf[10] = val;
                    end
                end else if (a7 == 32'd11) begin
                    $write("%c", a0[7:0]);
                end else if (a7 == 32'd10 || a7 == 32'd93) begin
                    #4 clk = 1'b1;
                    #5 clk = 1'b0;
                    running = 1'b0;
                end
            end

            if (running) begin
                #4 clk = 1'b1;
                #5 clk = 1'b0;
            end
        end

        if (fd != 32'h8000_0000)
            $fclose(fd);
        $finish;
    end
endmodule
