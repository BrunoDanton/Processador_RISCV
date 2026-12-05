/**
 * @module dmem
 * @brief Memoria de Dados (Data Memory) RAM de 32 bits (16 KB = 4096 palavras: 0x0000..0x3FFF).
 */
module dmem(input             clk, re, we,
            input      [2:0]  funct3,
            input      [31:0] a, wd,
            output reg [31:0] rd,
            output            fault);

    reg [31:0] RAM[0:4095];
    integer i;

    initial begin
        for (i = 0; i < 4096; i = i + 1)
            RAM[i] = 32'b0;
    end

    wire access      = re | we;
    wire out_of_rng  = (a[31:14] != 18'b0); // valido apenas 0x0000..0x3FFF
    wire misalign_h  = (funct3 == 3'b001 || funct3 == 3'b101) && (a[0] != 1'b0);
    wire misalign_w  = (funct3 == 3'b010) && (a[1:0] != 2'b00);

    assign fault = access && (out_of_rng || misalign_h || misalign_w);

    wire [31:0] word = out_of_rng ? 32'b0 : RAM[a[13:2]];
    reg  [7:0]  byte_val;
    reg  [15:0] half_val;

    always @(*) begin
        case (a[1:0])
            2'b00: byte_val = word[7:0];
            2'b01: byte_val = word[15:8];
            2'b10: byte_val = word[23:16];
            2'b11: byte_val = word[31:24];
        endcase

        half_val = a[1] ? word[31:16] : word[15:0];

        case (funct3)
            3'b000:  rd = {{24{byte_val[7]}}, byte_val};   // lb
            3'b001:  rd = {{16{half_val[15]}}, half_val};  // lh
            3'b010:  rd = word;                            // lw
            3'b100:  rd = {24'b0, byte_val};               // lbu
            3'b101:  rd = {16'b0, half_val};               // lhu
            default: rd = word;
        endcase
    end

    // Escrita sincrona com mascara de byte/meia-palavra/palavra
    always @(posedge clk) begin
        if (we && !fault) begin
            case (funct3)
                3'b000: begin // sb
                    case (a[1:0])
                        2'b00: RAM[a[13:2]][7:0]   <= wd[7:0];
                        2'b01: RAM[a[13:2]][15:8]  <= wd[7:0];
                        2'b10: RAM[a[13:2]][23:16] <= wd[7:0];
                        2'b11: RAM[a[13:2]][31:24] <= wd[7:0];
                    endcase
                end
                3'b001: begin // sh
                    if (a[1])
                        RAM[a[13:2]][31:16] <= wd[15:0];
                    else
                        RAM[a[13:2]][15:0]  <= wd[15:0];
                end
                3'b010: begin // sw
                    RAM[a[13:2]] <= wd;
                end
                default: ;
            endcase
        end
    end

endmodule
