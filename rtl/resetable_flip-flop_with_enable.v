/**
 * @module flopenr
 * @brief Registrador / Flip-Flop tipo D parametrizavel com reset assincrono e enable de escrita.
 */
module flopenr #(parameter WIDTH = 8)
                (input                  clk, reset, en,
                 input      [WIDTH-1:0] d,
                 output reg [WIDTH-1:0] q);

    always @(posedge clk or posedge reset) begin
        if (reset)   q <= {WIDTH{1'b0}};
        else if (en) q <= d;
    end
endmodule
