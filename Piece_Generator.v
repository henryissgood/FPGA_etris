module Piece_Generator (
    input  wire       clk,        // 遊戲主時脈
    input  wire       rst,
    input  wire       load_seed,  // 遊戲開始訊號 (One-pulse)
    input  wire [7:0] seed_in,    // 來自 Seed_Generator 的共用種子
    input  wire       next_piece, // 要求新方塊的訊號 (必須是 One-pulse)
    output wire [2:0] shape       // 輸出的方塊種類 (0 ~ 6)
);

    reg [7:0] lfsr_reg;
    
    // 與 Seed_Generator 使用相同的多項式
    wire feedback = lfsr_reg[7] ^ lfsr_reg[5] ^ lfsr_reg[4] ^ lfsr_reg[3];

    always @(posedge clk) begin
        if (rst) begin
            lfsr_reg <= 8'hA5; // 隨便給個非零初始值
        end else if (load_seed) begin
            // 遊戲開始時，載入共用種子
            // 防呆機制：確保不會載入 0 導致 LFSR 卡死
            lfsr_reg <= (seed_in == 8'd0) ? 8'hFF : seed_in; 
        end else if (next_piece) begin
            // 只有當玩家需要新方塊時，才推移一次 LFSR
            lfsr_reg <= {lfsr_reg[6:0], feedback};
        end
    end

    // 將 8-bit 的亂數 (0~255) 轉換為 7 種方塊 (0~6)
    // 註：在現代 FPGA (如 Vivado) 中，對常數取餘數 (% 7) 會被優化為組合邏輯，
    // 不會生成笨重的除法器，因此可以直接這樣寫，是最省事且分佈均勻的做法。
    assign shape = lfsr_reg % 7; 

endmodule