module Tetromino_ROM (
    input  wire [2:0] shape, // 方塊種類 0~6
    input  wire [1:0] rot,   // 旋轉狀態 0~3

    // 輸出 4 個小方塊相對於中心點的 (X, Y) 位移量 (使用 signed 3-bit: -4 ~ +3)
    output wire signed [2:0] dx0, output wire signed [2:0] dy0,
    output wire signed [2:0] dx1, output wire signed [2:0] dy1,
    output wire signed [2:0] dx2, output wire signed [2:0] dy2,
    output wire signed [2:0] dx3, output wire signed [2:0] dy3
);

    // ===================================================================
    // 使用明確的二補數二進位定義，徹底避開 Verilog 負數常數解析錯誤
    // ===================================================================
    localparam N1 = 3'b111; // -1
    localparam P0 = 3'b000; //  0
    localparam P1 = 3'b001; //  1
    localparam P2 = 3'b010; //  2

    reg [23:0] rom_data; // 打包 8 個 3-bit 參數

    always @(*) begin
        // ★ 核心修正：將索引改為 0~6，對齊亂數產生器的輸出 (0~6)
        case (shape)
            3'd0: begin // 0: I 形 (Cyan 青色) - 依照圖片為 4 格長條
                if (rot == 0 || rot == 2)
                     rom_data = {N1, P0,  P0, P0,  P1, P0,  P2, P0}; // 橫躺
                else rom_data = {P0, N1,  P0, P0,  P0, P1,  P0, P2}; // 直立
            end
            3'd1: begin // 1: J 形 (Blue 藍色)
                case (rot)
                    0: rom_data = {N1, N1,  N1, P0,  P0, P0,  P1, P0};
                    1: rom_data = {P0, N1,  P1, N1,  P0, P0,  P0, P1};
                    2: rom_data = {N1, P0,  P0, P0,  P1, P0,  P1, P1};
                    3: rom_data = {P0, N1,  P0, P0,  N1, P1,  P0, P1};
                endcase
            end
            3'd2: begin // 2: L 形 (Orange 橘色)
                case (rot)
                    0: rom_data = {P1, N1,  N1, P0,  P0, P0,  P1, P0};
                    1: rom_data = {P0, N1,  P0, P0,  P0, P1,  P1, P1};
                    2: rom_data = {N1, P0,  P0, P0,  P1, P0,  N1, P1};
                    3: rom_data = {N1, N1,  P0, N1,  P0, P0,  P0, P1};
                endcase
            end
            3'd3: begin // 3: O 形 (Yellow 黃色) - 2x2 正方形，不需旋轉
                rom_data = {P0, P0,  P1, P0,  P0, P1,  P1, P1};
            end
            3'd4: begin // 4: S 形 (Green 綠色)
                if (rot == 0 || rot == 2)
                     rom_data = {P0, N1,  P1, N1,  N1, P0,  P0, P0};
                else rom_data = {P0, N1,  P0, P0,  P1, P0,  P1, P1};
            end
            3'd5: begin // 5: T 形 (Purple 紫色)
                case (rot)
                    0: rom_data = {P0, N1,  N1, P0,  P0, P0,  P1, P0};
                    1: rom_data = {P0, N1,  P0, P0,  P1, P0,  P0, P1};
                    2: rom_data = {N1, P0,  P0, P0,  P1, P0,  P0, P1};
                    3: rom_data = {P0, N1,  N1, P0,  P0, P0,  P0, P1};
                endcase
            end
            3'd6: begin // 6: Z 形 (Red 紅色)
                if (rot == 0 || rot == 2)
                     rom_data = {N1, N1,  P0, N1,  P0, P0,  P1, P0};
                else rom_data = {P1, N1,  P0, P0,  P1, P0,  P0, P1};
            end
            default: rom_data = 24'd0;
        endcase
    end

    // 解包資料 (輸出到引擎的位移量)
    assign {dx0, dy0, dx1, dy1, dx2, dy2, dx3, dy3} = rom_data;

endmodule