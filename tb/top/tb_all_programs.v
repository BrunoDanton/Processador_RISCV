`timescale 1ns/1ps

module tb_all_programs;
    reg         clk;
    reg         reset;
    wire [31:0] WriteData, DataAdr;
    wire        MemWrite;

    top #(.IMEM_FILE("")) dut(clk, reset, WriteData, DataAdr, MemWrite);

    integer passed_tests;
    integer failed_tests;

    integer in_buf[0:255];
    integer in_pos;
    integer out_buf[0:255];
    integer out_cnt;

    task clear_state;
        integer i;
        begin
            for (i = 0; i < 2048; i = i + 1)
                dut.imem.RAM[i] = 32'b0;
            for (i = 0; i < 4096; i = i + 1)
                dut.dmem.RAM[i] = 32'b0;
            for (i = 0; i < 32; i = i + 1)
                dut.rvsingle.dp.rf.rf[i] = 32'b0;
        end
    endtask

    task load_imem;
        input [1023:0] filename;
        integer fd, idx;
        reg [31:0] word;
        begin
            fd = $fopen(filename, "r");
            if (fd == 0) begin
                $display("ERRO: nao foi possivel abrir %0s", filename);
            end else begin
                idx = 0;
                while (!$feof(fd) && idx < 2048) begin
                    if ($fscanf(fd, "%h", word) == 1) begin
                        dut.imem.RAM[idx] = word;
                        idx = idx + 1;
                    end
                end
                $fclose(fd);
            end
        end
    endtask

    task run_program;
        input  integer max_cycles;
        output integer stop_reason;
        output integer inst_count;
        output integer exit_code;
        output [31:0]  final_pc;
        integer        cycle;
        reg            running;
        reg    [31:0]  a0, a7;
        begin
            stop_reason = 5;
            inst_count  = 0;
            exit_code   = 0;
            final_pc    = 32'b0;
            running     = 1'b1;

            clk   = 1'b0;
            reset = 1'b1;
            #5;
            reset = 1'b0;
            #5;

            for (cycle = 0; cycle < max_cycles && running; cycle = cycle + 1) begin
                #1;
                if (dut.Instr === 32'h00000000) begin
                    stop_reason = 0;
                    final_pc    = dut.PC;
                    running     = 1'b0;
                end else if (dut.MemFault) begin
                    inst_count  = inst_count + 1;
                    stop_reason = 3;
                    final_pc    = dut.PC;
                    running     = 1'b0;
                end else if (dut.Ebreak) begin
                    inst_count  = inst_count + 1;
                    stop_reason = 2;
                    final_pc    = dut.PC;
                    running     = 1'b0;
                end else if (dut.Ecall) begin
                    a0 = dut.rvsingle.dp.rf.rf[10];
                    a7 = dut.rvsingle.dp.rf.rf[17];
                    if (a7 == 32'd1) begin
                        $write("%0d", $signed(a0));
                        if (out_cnt < 256) begin
                            out_buf[out_cnt] = $signed(a0);
                            out_cnt = out_cnt + 1;
                        end
                    end else if (a7 == 32'd5) begin
                        dut.rvsingle.dp.rf.rf[10] = in_buf[in_pos];
                        in_pos = in_pos + 1;
                    end else if (a7 == 32'd11) begin
                        $write("%c", a0[7:0]);
                    end else if (a7 == 32'd10) begin
                        inst_count  = inst_count + 1;
                        #4 clk = 1'b1;
                        #5 clk = 1'b0;
                        stop_reason = 1;
                        exit_code   = 0;
                        final_pc    = dut.PC;
                        running     = 1'b0;
                    end else if (a7 == 32'd93) begin
                        inst_count  = inst_count + 1;
                        #4 clk = 1'b1;
                        #5 clk = 1'b0;
                        stop_reason = 1;
                        exit_code   = $signed(a0);
                        final_pc    = dut.PC;
                        running     = 1'b0;
                    end
                end

                if (running) begin
                    inst_count = inst_count + 1;
                    #4 clk = 1'b1;
                    #5 clk = 1'b0;
                end
            end
        end
    endtask

    integer reason, count, code;
    reg [31:0] pc_end;

    initial begin
        passed_tests = 0;
        failed_tests = 0;

        $display("  TESTE DO PROCESSADOR RV32I");
        $display("");

        $display("[TESTE 1] programas/riscvtest.txt (knapsack01 - 5 casos de teste)");
        clear_state();
        load_imem("programas/riscvtest.txt");
        in_pos  = 0;
        out_cnt = 0;

        in_buf[0]  = 5;
        in_buf[1]  = 1;  in_buf[2]  = 3;  in_buf[3]  = 3;
        in_buf[4]  = 6;  in_buf[5]  = 2;
        in_buf[6]  = 19; in_buf[7]  = 8;  in_buf[8]  = 19;
        in_buf[9]  = 69; in_buf[10] = 9;  in_buf[11] = 4;
        in_buf[12] = 7;  in_buf[13] = 12;
        in_buf[14] = 1;  in_buf[15] = 1;  in_buf[16] = 1;  in_buf[17] = 17;
        in_buf[18] = 1;  in_buf[19] = 1;  in_buf[20] = 1;
        in_buf[21] = 3;  in_buf[22] = 10;
        in_buf[23] = 2;  in_buf[24] = 6;  in_buf[25] = 3;
        in_buf[26] = 2;  in_buf[27] = 5;
        in_buf[28] = 1;  in_buf[29] = 1;
        $display("  Saida:");
        run_program(10000, reason, count, code, pc_end);
        if (reason == 1 && code == 0 && out_cnt == 13 &&
            out_buf[0] == 1 && out_buf[1] == 1 &&
            out_buf[2] == -1 &&
            out_buf[3] == 6 &&
            out_buf[4] == 1 && out_buf[5] == 2 && out_buf[6] == 3 &&
            out_buf[7] == 5 && out_buf[8] == 6 && out_buf[9] == 7 &&
            out_buf[10] == 1 && out_buf[11] == 2 &&
            out_buf[12] == -1) begin
            $display("  -> PASSOU (inst=%0d, PC=0x%08h, 5/5 casos corretos)\n", count, pc_end);
            passed_tests = passed_tests + 1;
        end else begin
            $display("  -> FALHOU (reason=%0d, inst=%0d, out_cnt=%0d)\n", reason, count, out_cnt);
            failed_tests = failed_tests + 1;
        end

        $display("  RESUMO: %0d/%0d testes passaram (%0d falharam)",
                 passed_tests, passed_tests + failed_tests, failed_tests);

        if (failed_tests != 0)
            $fatal(1, "Alguns testes falharam!");
        $finish;
    end
endmodule
