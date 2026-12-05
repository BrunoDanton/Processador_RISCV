/**
 * @module imem
 * @brief Memoria de Instrucoes (Instruction Memory) ROM de 32 bits (8 KB = 2048 palavras).
 */
module imem #(parameter INIT_FILE = "programas/riscvtest.txt")
            (input  [31:0] a,
             output [31:0] rd);

    reg [31:0] RAM[0:2047];
    integer i, fd, idx;
    reg [31:0] word;

    initial begin
        for (i = 0; i < 2048; i = i + 1)
            RAM[i] = 32'b0;
        if (INIT_FILE != "") begin
            fd = $fopen(INIT_FILE, "r");
            if (fd != 0) begin
                idx = 0;
                while (!$feof(fd) && idx < 2048) begin
                    if ($fscanf(fd, "%h", word) == 1) begin
                        RAM[idx] = word;
                        idx = idx + 1;
                    end
                end
                $fclose(fd);
            end
        end
    end

    // Alinhamento por palavra (endereco dividido por 4: a[12:2]), faixa 0x0000..0x1FFF
    assign rd = (a[31:13] == 19'b0) ? RAM[a[12:2]] : 32'b0;

endmodule
