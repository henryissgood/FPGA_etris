module Tetris_Engine (
    input  wire        clk,             
    input  wire        rst,             
    input  wire        tick_100Hz,      
    
    input  wire        btn_left,
    input  wire        btn_right,
    input  wire        btn_rotate,
    input  wire        btn_soft,        
    input  wire        tick_fall,       
    
    input  wire [2:0]  next_shape,      
    
    input  wire [1:0]  attack_in,       
    output reg  [1:0]  attack_out,      
    
    output reg  [15:0] score,           
    
    input  wire        global_game_over,
    output reg         dead_flag,       

    input  wire [3:0]  vga_req_col,     
    input  wire [4:0]  vga_req_row,     
    output reg  [3:0]  vga_grid_color,  
    output reg  [3:0]  vga_act_color    
);

    reg [3:0] grid [0:19][0:9];
    reg signed [5:0] piece_x, piece_y;
    reg [2:0]        piece_type;
    reg [1:0]        piece_rot; 

    localparam IDLE=0, SPAWN=1, ACTIVE=2, LOCK=3, CLEAR_LINE=4, GARBAGE=5, GAME_OVER=6;
    reg [2:0] state;

    reg soft_lock;
    always @(posedge clk) begin
        if (rst) soft_lock <= 0;
        else if (state == SPAWN) soft_lock <= 1;    
        else if (!btn_soft) soft_lock <= 0;         
    end
    wire valid_soft = btn_soft && !soft_lock;       

    reg [3:0] rand_hole;
    always @(posedge clk) begin
        if (rand_hole == 9) rand_hole <= 0;
        else rand_hole <= rand_hole + 1;
    end

    reg [4:0] pending_garbage;
    always @(posedge clk) begin
        if (rst) pending_garbage <= 0;
        else begin
            if (attack_in > 0 && state == GARBAGE) pending_garbage <= pending_garbage + attack_in - 1;
            else if (attack_in > 0) pending_garbage <= pending_garbage + attack_in;
            else if (state == GARBAGE) pending_garbage <= pending_garbage - 1;
        end
    end

    wire signed [2:0] dx[0:3], dy[0:3];
    Tetromino_ROM rom_current (.shape(piece_type), .rot(piece_rot), .dx0(dx[0]), .dy0(dy[0]), .dx1(dx[1]), .dy1(dy[1]), .dx2(dx[2]), .dy2(dy[2]), .dx3(dx[3]), .dy3(dy[3]));

    wire signed [5:0] bx [0:3], by [0:3];
    assign bx[0] = piece_x + dx[0]; assign by[0] = piece_y + dy[0];
    assign bx[1] = piece_x + dx[1]; assign by[1] = piece_y + dy[1];
    assign bx[2] = piece_x + dx[2]; assign by[2] = piece_y + dy[2];
    assign bx[3] = piece_x + dx[3]; assign by[3] = piece_y + dy[3];

    wire [1:0] next_rot = piece_rot + 1;
    wire signed [2:0] ndx[0:3], ndy[0:3];
    Tetromino_ROM rom_next (.shape(piece_type), .rot(next_rot), .dx0(ndx[0]), .dy0(ndy[0]), .dx1(ndx[1]), .dy1(ndy[1]), .dx2(ndx[2]), .dy2(ndy[2]), .dx3(ndx[3]), .dy3(ndy[3]));

    reg c_down, c_left, c_right, c_rot;
    integer i;
    always @(*) begin
        c_down=0; c_left=0; c_right=0; c_rot=0;
        for (i=0; i<4; i=i+1) begin
            if (by[i] >= 19) c_down=1;
            else if (bx[i]>=0 && bx[i]<=9 && by[i]>=0) if (grid[by[i]+1][bx[i]]!=0) c_down=1;
            if (bx[i] <= 0) c_left=1;
            else if (bx[i]>0 && bx[i]<=9 && by[i]>=0 && by[i]<=19) if (grid[by[i]][bx[i]-1]!=0) c_left=1;
            if (bx[i] >= 9) c_right=1;
            else if (bx[i]>=0 && bx[i]<9 && by[i]>=0 && by[i]<=19) if (grid[by[i]][bx[i]+1]!=0) c_right=1;
            if (piece_x+ndx[i]<0 || piece_x+ndx[i]>9 || piece_y+ndy[i]>19) c_rot=1;
            else if (piece_x+ndx[i]>=0 && piece_x+ndx[i]<=9 && piece_y+ndy[i]>=0) if (grid[piece_y+ndy[i]][piece_x+ndx[i]]!=0) c_rot=1;
        end
    end

    reg signed [5:0] clear_y;
    reg [2:0] cleared_count;
    wire row_full = (clear_y>=0 && clear_y<20) ? (grid[clear_y][0]!=0 && grid[clear_y][1]!=0 && grid[clear_y][2]!=0 && grid[clear_y][3]!=0 && grid[clear_y][4]!=0 && grid[clear_y][5]!=0 && grid[clear_y][6]!=0 && grid[clear_y][7]!=0 && grid[clear_y][8]!=0 && grid[clear_y][9]!=0) : 0;

    integer r, c, k; 
    
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE; attack_out <= 0; score <= 0; cleared_count <= 0; dead_flag <= 0;
            for (r = 0; r < 20; r = r + 1) for (c = 0; c < 10; c = c + 1) grid[r][c] <= 4'd0;
        end else if (global_game_over && state != GAME_OVER) begin
            state <= GAME_OVER;
        end else begin
            attack_out <= 0; 
            case (state)
                IDLE: begin
                    for (r = 0; r < 20; r = r + 1) for (c = 0; c < 10; c = c + 1) grid[r][c] <= 4'd0;
                    score <= 0; dead_flag <= 0; state <= SPAWN;
                end
                SPAWN: begin
                    piece_type <= next_shape; piece_x <= 4; piece_y <= 0; piece_rot <= 0;
                    if (grid[0][4] != 4'd0) begin
                        dead_flag <= 1; 
                        state <= GAME_OVER; 
                    end else state <= ACTIVE;
                end
                ACTIVE: begin
                    if (pending_garbage > 0) begin
                        state <= GARBAGE;
                    end else begin
                        // ★ 手感終極修正：玩家按鍵互斥，絕不干擾下落！
                        if (btn_left && !c_left) piece_x <= piece_x - 1;
                        else if (btn_right && !c_right) piece_x <= piece_x + 1;
                        else if (btn_rotate && !c_rot) piece_rot <= next_rot;
                        
                        // ★ 下落邏輯獨立出來！
                        if (tick_fall || (valid_soft && tick_100Hz)) begin
                            if (c_down) state <= LOCK; 
                            else piece_y <= piece_y + 1; 
                        end
                    end
                end
                LOCK: begin
                    for (k = 0; k < 4; k = k + 1) if (by[k] >= 0 && by[k] < 20 && bx[k] >= 0 && bx[k] < 10) grid[by[k]][bx[k]] <= piece_type + 4'd1; 
                    clear_y <= 19; cleared_count <= 0; state <= CLEAR_LINE;
                end
                CLEAR_LINE: begin
                    if (clear_y >= 0) begin
                        if (row_full) begin
                            cleared_count <= cleared_count + 1; score <= score + 100;
                            for (r = 19; r > 0; r = r - 1) if (r <= clear_y) for (c = 0; c < 10; c = c + 1) grid[r][c] <= grid[r-1][c];
                            for (c = 0; c < 10; c = c + 1) grid[0][c] <= 0; 
                        end else clear_y <= clear_y - 1; 
                    end else begin
                        // ★ 保留完美的攻擊判定
                        if (cleared_count == 2) attack_out <= 2'd1;
                        else if (cleared_count == 3) attack_out <= 2'd2;
                        else if (cleared_count >= 4) attack_out <= 2'd3; 
                        
                        if (pending_garbage > 0) state <= GARBAGE; else state <= SPAWN;
                    end
                end
                GARBAGE: begin
                    for (r = 0; r < 19; r = r + 1) for (c = 0; c < 10; c = c + 1) grid[r][c] <= grid[r+1][c];
                    for (c = 0; c < 10; c = c + 1) grid[19][c] <= (c == rand_hole) ? 4'd0 : 4'd8; 
                    if (pending_garbage > 1) state <= GARBAGE; else state <= SPAWN;
                end
                GAME_OVER: begin end
                default: state <= IDLE;
            endcase
        end
    end

    always @(*) begin
        vga_grid_color = 4'd0; vga_act_color  = 4'd0;
        if (vga_req_row < 20 && vga_req_col < 10) vga_grid_color = grid[vga_req_row][vga_req_col];
        for (i = 0; i < 4; i = i + 1) begin
            if (vga_req_col == bx[i] && vga_req_row == by[i]) begin
                if (state == ACTIVE) vga_act_color = piece_type + 4'd1;
            end
        end
    end
endmodule