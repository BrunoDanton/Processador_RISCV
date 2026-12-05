/**
 * @module alu
 * @brief Unidade Logica e Aritmetica (ALU) de 32 bits para RV32I completo.
 */
module alu(input      [31:0] a, b,
           input      [3:0]  alucontrol,
           output reg [31:0] result,
           output            zero,
           output            lt,
           output            ltu);

    wire [31:0] condinvb;
    wire [31:0] sum;

    // Se alucontrol == 4'b0001 (subtracao), inverte 'b' e soma 1 (a + ~b + 1)
    assign condinvb = (alucontrol == 4'b0001) ? ~b : b;
    assign sum = a + condinvb + (alucontrol == 4'b0001);

    assign lt  = ($signed(a) < $signed(b));
    assign ltu = (a < b);

    always @(*) begin
        case (alucontrol)
            4'b0000: result = sum;                          // add
            4'b0001: result = sum;                          // sub
            4'b0010: result = a & b;                        // and
            4'b0011: result = a | b;                        // or
            4'b0100: result = a ^ b;                        // xor
            4'b0101: result = {31'b0, lt};                  // slt
            4'b0110: result = {31'b0, ltu};                 // sltu
            4'b0111: result = a << b[4:0];                  // sll
            4'b1000: result = a >> b[4:0];                  // srl
            4'b1001: result = $signed(a) >>> b[4:0];        // sra
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);

endmodule
