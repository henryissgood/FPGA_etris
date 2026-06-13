module VGA_Controller (
    input  wire        clk_25M,      
    input  wire        rst,          
    output wire [3:0]  p1_req_col, output wire [4:0]  p1_req_row, input wire [3:0] p1_grid_color, input wire [3:0] p1_act_color,
    output wire [3:0]  p2_req_col, output wire [4:0]  p2_req_row, input wire [3:0] p2_grid_color, input wire [3:0] p2_act_color,
    output reg         hsync, output reg vsync, output reg [3:0] vga_r, output reg [3:0] vga_g, output reg [3:0] vga_b
);

    localparam H_DISPLAY = 640, H_FRONT = 16, H_SYNC = 96, H_BACK = 48, H_TOTAL = 800;
    localparam V_DISPLAY = 480, V_FRONT = 10, V_SYNC = 2,  V_BACK = 33, V_TOTAL = 525;

    reg [9:0] h_cnt, v_cnt;
    wire video_on; wire [9:0] pixel_x, pixel_y;

    always @(posedge clk_25M) begin
        if (rst) begin h_cnt <= 0; v_cnt <= 0; end 
        else if (h_cnt == H_TOTAL - 1) begin h_cnt <= 0; v_cnt <= (v_cnt == V_TOTAL - 1) ? 0 : v_cnt + 1; end 
        else h_cnt <= h_cnt + 1;
    end

    always @(posedge clk_25M) begin
        hsync <= ~((h_cnt >= H_DISPLAY + H_FRONT) && (h_cnt < H_DISPLAY + H_FRONT + H_SYNC));
        vsync <= ~((v_cnt >= V_DISPLAY + V_FRONT) && (v_cnt < V_DISPLAY + V_FRONT + V_SYNC));
    end

    assign video_on = (h_cnt < H_DISPLAY) && (v_cnt < V_DISPLAY);
    assign pixel_x  = video_on ? h_cnt : 10'd0;
    assign pixel_y  = video_on ? v_cnt : 10'd0;

    wire in_p1_area = (pixel_x >= 40 && pixel_x < 240) && (pixel_y >= 40 && pixel_y < 440);
    assign p1_req_col = in_p1_area ? (pixel_x - 40) / 20 : 0;
    assign p1_req_row = in_p1_area ? (pixel_y - 40) / 20 : 0;

    wire in_p2_area = (pixel_x >= 400 && pixel_x < 600) && (pixel_y >= 40 && pixel_y < 440);
    assign p2_req_col = in_p2_area ? (pixel_x - 400) / 20 : 0;
    assign p2_req_row = in_p2_area ? (pixel_y - 40) / 20 : 0;

    // ★ 繪製 P1 和 P2 標籤 (座標系硬體刻字)
    wire draw_P1 = 
        (pixel_x >= 100 && pixel_x < 105 && pixel_y >= 10 && pixel_y < 35) || // P 直線
        (pixel_x >= 100 && pixel_x < 115 && pixel_y >= 10 && pixel_y < 15) || // P 上橫
        (pixel_x >= 100 && pixel_x < 115 && pixel_y >= 20 && pixel_y < 25) || // P 中橫
        (pixel_x >= 110 && pixel_x < 115 && pixel_y >= 10 && pixel_y < 25) || // P 右豎
        (pixel_x >= 125 && pixel_x < 130 && pixel_y >= 10 && pixel_y < 35);   // 1 直線
        
    wire draw_P2 = 
        (pixel_x >= 460 && pixel_x < 465 && pixel_y >= 10 && pixel_y < 35) || // P 直線
        (pixel_x >= 460 && pixel_x < 475 && pixel_y >= 10 && pixel_y < 15) || // P 上橫
        (pixel_x >= 460 && pixel_x < 475 && pixel_y >= 20 && pixel_y < 25) || // P 中橫
        (pixel_x >= 470 && pixel_x < 475 && pixel_y >= 10 && pixel_y < 25) || // P 右豎
        (pixel_x >= 485 && pixel_x < 500 && pixel_y >= 10 && pixel_y < 15) || // 2 上橫
        (pixel_x >= 495 && pixel_x < 500 && pixel_y >= 10 && pixel_y < 25) || // 2 右豎
        (pixel_x >= 485 && pixel_x < 500 && pixel_y >= 20 && pixel_y < 25) || // 2 中橫
        (pixel_x >= 485 && pixel_x < 490 && pixel_y >= 20 && pixel_y < 35) || // 2 左豎
        (pixel_x >= 485 && pixel_x < 500 && pixel_y >= 30 && pixel_y < 35);   // 2 下橫

    reg [3:0] final_color_code;
    always @(*) begin
        final_color_code = 4'd0;
        if (video_on) begin
            if (draw_P1 || draw_P2) begin
                final_color_code = 4'd14; // ★ 14: 白色標籤
            end else if (in_p1_area) begin
                if ((pixel_x - 40) % 20 == 0 || (pixel_y - 40) % 20 == 0 || pixel_x == 239 || pixel_y == 439) final_color_code = 4'd15;
                else if (p1_act_color != 4'd0) final_color_code = p1_act_color;
                else final_color_code = p1_grid_color;
            end else if (in_p2_area) begin
                if ((pixel_x - 400) % 20 == 0 || (pixel_y - 40) % 20 == 0 || pixel_x == 599 || pixel_y == 439) final_color_code = 4'd15;
                else if (p2_act_color != 4'd0) final_color_code = p2_act_color;
                else final_color_code = p2_grid_color;
            end
        end
    end

    always @(posedge clk_25M) begin
        if (!video_on) {vga_r, vga_g, vga_b} <= 12'h000;
        else case (final_color_code)
            4'd1: {vga_r, vga_g, vga_b} <= 12'h0FF; 4'd2: {vga_r, vga_g, vga_b} <= 12'h00F;
            4'd3: {vga_r, vga_g, vga_b} <= 12'hF80; 4'd4: {vga_r, vga_g, vga_b} <= 12'hFF0;
            4'd5: {vga_r, vga_g, vga_b} <= 12'h0F0; 4'd6: {vga_r, vga_g, vga_b} <= 12'h808;
            4'd7: {vga_r, vga_g, vga_b} <= 12'hF00; 4'd8: {vga_r, vga_g, vga_b} <= 12'h999; // 垃圾淺灰
            4'd14:{vga_r, vga_g, vga_b} <= 12'hFFF; // 標籤純白
            4'd15:{vga_r, vga_g, vga_b} <= 12'h333; // 網格深灰
            default: {vga_r, vga_g, vga_b} <= 12'h000;
        endcase
    end
endmodule