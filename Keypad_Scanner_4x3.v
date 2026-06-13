module Keypad_Scanner_4x3 (
    input  wire       clk_scan,   
    input  wire       rst,
    input  wire [2:0] col,        
    output reg  [3:0] row,        
    
    // 嚴格對應的遊戲按鍵定義
    output reg        btn_left,   // 按鍵 1
    output reg        btn_right,  // 按鍵 3
    output reg        btn_rotate, // 按鍵 4 或 6
    output reg        btn_soft    // 按鍵 5
);

    reg [1:0] scan_state;

    always @(posedge clk_scan) begin
        if (rst) begin
            scan_state <= 2'd0;
            row <= 4'b0001;
            btn_left <= 0; btn_right <= 0; btn_rotate <= 0; btn_soft <= 0;
        end else begin
            case (scan_state)
                2'd0: begin
                    // 掃描 Row 0 (按鍵 1, 2, 3)
                    btn_left  <= col[0]; // 數字 1 (左移)
                    btn_right <= col[2]; // 數字 3 (右移)
                    row <= 4'b0010;      // 準備下一行
                    scan_state <= 2'd1;
                end
                2'd1: begin
                    // 掃描 Row 1 (按鍵 4, 5, 6)
                    btn_rotate <= col[0] | col[2]; // 數字 4 或 6 (旋轉)
                    btn_soft   <= col[1];          // 數字 5 (加速)
                    row <= 4'b0100;      // 準備下一行
                    scan_state <= 2'd2;
                end
                2'd2: begin
                    // 掃描 Row 2 (按鍵 7, 8, 9)
                    row <= 4'b1000;
                    scan_state <= 2'd3;
                end
                2'd3: begin
                    // 掃描 Row 3 (*, 0, #)
                    row <= 4'b0001;      // 回到第一行
                    scan_state <= 2'd0;
                end
            endcase
        end
    end
endmodule