// ---------------------------------------------------------
// Module: clock_generator (除頻器)
// Description: 將 100MHz 主時脈轉換為 VGA 時脈與各系統所需的脈衝
// ---------------------------------------------------------
module clock_generator (
    input  wire clk_100M,     // 系統主時脈 (100MHz, 對應 E3 腳位)
    input  wire rst_n,        // 非同步重置 (Active Low)
    
    output wire clk_25M,      // VGA 專用的實體時脈 (25MHz)
    output wire tick_100Hz,   // 按鍵防彈跳取樣用脈衝 (100Hz)
    output wire tick_game     // 遊戲自然下落用脈衝 (預設 2Hz)
);

    // ==========================================
    // 1. 產生 25MHz VGA 時脈 (100MHz 除以 4)
    // ==========================================
    reg [1:0] cnt_vga;
    always @(posedge clk_100M or negedge rst_n) begin
        if (!rst_n)
            cnt_vga <= 2'b00;
        else
            cnt_vga <= cnt_vga + 1'b1;
    end
    // 取 2-bit 計數器的最高位元 (MSB)，剛好是一個頻率除以 4、佔空比 50% 的 25MHz 時脈
    assign clk_25M = cnt_vga[1]; 


    // ==========================================
    // 2. 產生 100Hz 防彈跳取樣脈衝
    // 計算: 100,000,000 / 100 = 1,000,000 週期
    // ==========================================
    reg [19:0] cnt_100Hz;
    always @(posedge clk_100M or negedge rst_n) begin
        if (!rst_n) begin
            cnt_100Hz <= 20'd0;
        end else begin
            if (cnt_100Hz == 20'd999_999)
                cnt_100Hz <= 20'd0;
            else
                cnt_100Hz <= cnt_100Hz + 1'b1;
        end
    end
    // 當計數器達到最大值時，輸出一個週期的 High (Pulse)
    assign tick_100Hz = (cnt_100Hz == 20'd999_999);


    // ==========================================
    // 3. 產生遊戲方塊下落脈衝 (預設 2Hz，即每秒掉半格)
    // 計算: 100,000,000 / 2 = 50,000,000 週期
    // ==========================================
    reg [25:0] cnt_game;
    always @(posedge clk_100M or negedge rst_n) begin
        if (!rst_n) begin
            cnt_game <= 26'd0;
        end else begin
            if (cnt_game == 26'd49_999_999)
                cnt_game <= 26'd0;
            else
                cnt_game <= cnt_game + 1'b1;
        end
    end
    // 當計數器達到最大值時，輸出一個週期的 High (Pulse)
    assign tick_game = (cnt_game == 26'd49_999_999);

endmodule