module Seven_Segment_Driver (
    input  wire        clk,        
    input  wire        rst,
    input  wire [15:0] score_p1,   
    input  wire [15:0] score_p2,   
    
    // ★ 新增判定結果接收
    input  wire        game_over,
    input  wire [1:0]  winner,     // 1: P1贏, 2: P2贏, 3: 平手
    
    output reg  [7:0]  seg_en,     
    output reg  [6:0]  seg_data    
);

    reg [16:0] scan_cnt; 
    always @(posedge clk) begin
        if (rst) scan_cnt <= 0;
        else scan_cnt <= scan_cnt + 1;
    end
    wire [2:0] scan_idx = scan_cnt[16:14]; 

    wire [3:0] p1_d3 = (score_p1 / 1000) % 10; wire [3:0] p1_d2 = (score_p1 / 100)  % 10;
    wire [3:0] p1_d1 = (score_p1 / 10)   % 10; wire [3:0] p1_d0 = (score_p1)        % 10;
    
    wire [3:0] p2_d3 = (score_p2 / 1000) % 10; wire [3:0] p2_d2 = (score_p2 / 100)  % 10;
    wire [3:0] p2_d1 = (score_p2 / 10)   % 10; wire [3:0] p2_d0 = (score_p2)        % 10;

    reg [3:0] current_digit;
    always @(*) begin
        if (!game_over) begin
            case (scan_idx) // 正常遊戲顯示分數
                3'd0: current_digit = p2_d0; 3'd1: current_digit = p2_d1;
                3'd2: current_digit = p2_d2; 3'd3: current_digit = p2_d3;
                3'd4: current_digit = p1_d0; 3'd5: current_digit = p1_d1;
                3'd6: current_digit = p1_d2; 3'd7: current_digit = p1_d3; 
            endcase
        end else begin
            // 遊戲結束，根據贏家顯示專屬字樣
            if (winner == 1) begin // P1 贏
                case (scan_idx)
                    3'd7: current_digit = 4'd10; // 'P'
                    3'd6: current_digit = 4'd1;  // '1'
                    3'd5: current_digit = 4'd11; // '-'
                    3'd4: current_digit = 4'd11; // '-'
                    3'd3: current_digit = p1_d3; 3'd2: current_digit = p1_d2;
                    3'd1: current_digit = p1_d1; 3'd0: current_digit = p1_d0;
                endcase
            end else if (winner == 2) begin // P2 贏
                case (scan_idx)
                    3'd7: current_digit = 4'd10; // 'P'
                    3'd6: current_digit = 4'd2;  // '2'
                    3'd5: current_digit = 4'd11; // '-'
                    3'd4: current_digit = 4'd11; // '-'
                    3'd3: current_digit = p2_d3; 3'd2: current_digit = p2_d2;
                    3'd1: current_digit = p2_d1; 3'd0: current_digit = p2_d0;
                endcase
            end else begin // 平手 (Tie)
                case (scan_idx)
                    3'd7: current_digit = 4'd12; // 't'
                    3'd6: current_digit = 4'd13; // 'I'
                    3'd5: current_digit = 4'd14; // 'E'
                    default: current_digit = 4'd15; // 空白
                endcase
            end
        end
    end

    always @(*) begin
        seg_en = 8'hFF; seg_en[scan_idx] = 1'b0; 
    end

    always @(*) begin
        case (current_digit) // Active Low 解碼器
            4'd0: seg_data = 7'b1000000; 4'd1: seg_data = 7'b1111001;
            4'd2: seg_data = 7'b0100100; 4'd3: seg_data = 7'b0110000;
            4'd4: seg_data = 7'b0011001; 4'd5: seg_data = 7'b0010010;
            4'd6: seg_data = 7'b0000010; 4'd7: seg_data = 7'b1111000;
            4'd8: seg_data = 7'b0000000; 4'd9: seg_data = 7'b0010000;
            // 擴充字元庫
            4'd10: seg_data = 7'b0001100; // 'P'
            4'd11: seg_data = 7'b0111111; // '-'
            4'd12: seg_data = 7'b0000111; // 't'
            4'd13: seg_data = 7'b1111001; // 'I'
            4'd14: seg_data = 7'b0000110; // 'E'
            4'd15: seg_data = 7'b1111111; // 空白
            default: seg_data = 7'b1111111; 
        endcase
    end
endmodule