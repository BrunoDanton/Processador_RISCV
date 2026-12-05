/**
 * @module adder
 * @brief Somador combinacional de 32 bits.
 */
module adder(input  [31:0] a, b,
             output [31:0] y);

    assign y = a + b;
endmodule
