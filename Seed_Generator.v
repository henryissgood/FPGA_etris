module Seed_Generator (
    input  wire       clk,        // 系統高頻時脈 (e.g., 100MHz)
    input  wire       rst,        // 系統重置
    output wire [7:0] random_seed // 隨時輸出的 8-bit 亂數種子
);

    reg [7:0] lfsr_reg;
    
    // 8-bit LFSR 多項式: x^8 + x^6 + x^5 + x^4 + 1
    // 對應的 tap 為 bit 7, 5, 4, 3 (0-indexed)
    wire feedback = lfsr_reg[7] ^ lfsr_reg[5] ^ lfsr_reg[4] ^ lfsr_reg[3];

    always @(posedge clk) begin
        if (rst) begin
            lfsr_reg <= 8'hFF; // LFSR 絕對不能為全 0，初始給 FF
        end else begin
            // 每個 clock 都在狂轉，產生無法預測的初始值
            lfsr_reg <= {lfsr_reg[6:0], feedback}; 
        end
    end

    assign random_seed = lfsr_reg;

endmodule
