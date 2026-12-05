/**
 * @module regfile
 * @brief Banco de Registradores (Register File) com 32 registradores de 32 bits.
 */
module regfile(input         clk,
               input         we3,
               input  [4:0]  a1, a2, a3,
               input  [31:0] wd3,
               output [31:0] rd1, rd2);

    reg [31:0] rf[31:0];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1)
            rf[i] = 32'b0;
    end

    // Escrita sincrona na borda de subida do clock
    always @(posedge clk) begin
        if (we3 && (a3 != 5'b0)) begin
            rf[a3] <= wd3;
        end
    end

    // Leitura combinacional: x0 sempre retorna zero no RISC-V
    assign rd1 = (a1 != 5'b0) ? rf[a1] : 32'b0;
    assign rd2 = (a2 != 5'b0) ? rf[a2] : 32'b0;

endmodule
