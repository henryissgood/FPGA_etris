module Top_Tetris (
    input  wire        clk,        
    input  wire        rst,        
    output wire [3:0]  p1_row, input  wire [2:0]  p1_col,
    output wire [3:0]  p2_row, input  wire [2:0]  p2_col,
    output wire        hsync, output wire        vsync,
    output wire [3:0]  vga_r, output wire [3:0]  vga_g, output wire [3:0]  vga_b,
    output wire [7:0]  seg_en, output wire [6:0]  seg_data
);

    wire clk_25M, tick_100Hz, tick_game;
    wire rst_n = ~rst; 
    clock_generator clk_gen (.clk_100M(clk), .rst_n(rst_n), .clk_25M(clk_25M), .tick_100Hz(tick_100Hz), .tick_game(tick_game));

    reg [2:0] fast_rand;
    always @(posedge clk) begin
        if (rst) fast_rand <= 3'd0; else if (fast_rand == 3'd6) fast_rand <= 3'd0; else fast_rand <= fast_rand + 1;
    end

    
    // 裁判機制：全域遊戲結束與贏家判定
    
    reg global_game_over;
    reg [1:0] winner; // 1: P1, 2: P2, 3: Tie
    wire p1_dead, p2_dead;
    wire [15:0] p1_score, p2_score;

    always @(posedge clk) begin
        if (rst) begin
            global_game_over <= 0;
            winner <= 0;
        end else if (!global_game_over) begin
            // 只要有任何一方發出死亡訊號，立刻凍結並結算
            if (p1_dead || p2_dead) begin
                global_game_over <= 1;
                if (p1_dead && !p2_dead) winner <= 2;      // P1 先死，P2 贏
                else if (p2_dead && !p1_dead) winner <= 1; // P2 先死，P1 贏
                else begin // 神奇地同時死亡，比分數
                    if (p1_score > p2_score) winner <= 1;
                    else if (p2_score > p1_score) winner <= 2;
                    else winner <= 3;
                end
            end
        end
    end

    // ==========================================
    // Player 1 
    // ==========================================
    wire p1_raw_left, p1_raw_right, p1_raw_rot, p1_raw_soft;
    Keypad_Scanner_4x3 p1_scanner (.clk_scan(tick_100Hz), .rst(rst), .col(p1_col), .row(p1_row), .btn_left(p1_raw_left), .btn_right(p1_raw_right), .btn_rotate(p1_raw_rot), .btn_soft(p1_raw_soft));

    reg [1:0] p1_l_reg, p1_r_reg, p1_rot_reg;
    always @(posedge clk) begin p1_l_reg <= {p1_l_reg[0], p1_raw_left}; p1_r_reg <= {p1_r_reg[0], p1_raw_right}; p1_rot_reg <= {p1_rot_reg[0], p1_raw_rot}; end
    wire p1_op_left = (p1_l_reg == 2'b01), p1_op_right = (p1_r_reg == 2'b01), p1_op_rot = (p1_rot_reg == 2'b01);

    wire [1:0] p1_attack_out, p2_attack_out; 
    wire [3:0] p1_req_col, p1_grid_color, p1_act_color;
    wire [4:0] p1_req_row;

    Tetris_Engine engine_p1 (
        .clk(clk), .rst(rst), .tick_100Hz(tick_100Hz),   
        .btn_left(p1_op_left), .btn_right(p1_op_right), .btn_rotate(p1_op_rot), .btn_soft(p1_raw_soft), .tick_fall(tick_game),
        .next_shape(fast_rand), .attack_in(p2_attack_out), .attack_out(p1_attack_out),
        .global_game_over(global_game_over), .dead_flag(p1_dead), .score(p1_score), // ★ 接入裁判機制
        .vga_req_col(p1_req_col), .vga_req_row(p1_req_row), .vga_grid_color(p1_grid_color), .vga_act_color(p1_act_color)
    );

    // ==========================================
    // Player 2 
    // ==========================================
    wire p2_raw_left, p2_raw_right, p2_raw_rot, p2_raw_soft;
    Keypad_Scanner_4x3 p2_scanner (.clk_scan(tick_100Hz), .rst(rst), .col(p2_col), .row(p2_row), .btn_left(p2_raw_left), .btn_right(p2_raw_right), .btn_rotate(p2_raw_rot), .btn_soft(p2_raw_soft));

    reg [1:0] p2_l_reg, p2_r_reg, p2_rot_reg;
    always @(posedge clk) begin p2_l_reg <= {p2_l_reg[0], p2_raw_left}; p2_r_reg <= {p2_r_reg[0], p2_raw_right}; p2_rot_reg <= {p2_rot_reg[0], p2_raw_rot}; end
    wire p2_op_left = (p2_l_reg == 2'b01), p2_op_right = (p2_r_reg == 2'b01), p2_op_rot = (p2_rot_reg == 2'b01);

    wire [3:0] p2_req_col, p2_grid_color, p2_act_color;
    wire [4:0] p2_req_row;

    Tetris_Engine engine_p2 (
        .clk(clk), .rst(rst), .tick_100Hz(tick_100Hz),
        .btn_left(p2_op_left), .btn_right(p2_op_right), .btn_rotate(p2_op_rot), .btn_soft(p2_raw_soft), .tick_fall(tick_game),
        .next_shape(fast_rand), .attack_in(p1_attack_out), .attack_out(p2_attack_out),
        .global_game_over(global_game_over), .dead_flag(p2_dead), .score(p2_score), // ★ 接入裁判機制
        .vga_req_col(p2_req_col), .vga_req_row(p2_req_row), .vga_grid_color(p2_grid_color), .vga_act_color(p2_act_color)
    );

    // ==========================================
    // 七段顯示器與 VGA
    // ==========================================
    Seven_Segment_Driver score_board (
        .clk(clk), .rst(rst), .score_p1(p1_score), .score_p2(p2_score),
        .game_over(global_game_over), .winner(winner), // ★ 把勝負結果傳給計分板顯示
        .seg_en(seg_en), .seg_data(seg_data)
    );

    VGA_Controller vga_ctrl (
        .clk_25M(clk_25M), .rst(rst),
        .p1_req_col(p1_req_col), .p1_req_row(p1_req_row), .p1_grid_color(p1_grid_color), .p1_act_color(p1_act_color),
        .p2_req_col(p2_req_col), .p2_req_row(p2_req_row), .p2_grid_color(p2_grid_color), .p2_act_color(p2_act_color),
        .hsync(hsync), .vsync(vsync), .vga_r(vga_r), .vga_g(vga_g), .vga_b(vga_b)
    );
endmodule