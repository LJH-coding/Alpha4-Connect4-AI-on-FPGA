module circle_display(
    input [4:0] row,
    input [4:0] col,
    output reg valid
);
    reg [0:24] mask;
    
    always @(*) begin
        case(row)
            5'd0:  mask = 25'b0000000111111111110000000;
            5'd1:  mask = 25'b0000001111111111111000000;
            5'd2:  mask = 25'b0000011111111111111100000;
            5'd3:  mask = 25'b0000111111111111111110000;
            5'd4:  mask = 25'b0001111111111111111111000;
            5'd5:  mask = 25'b0011111111111111111111100;
            5'd6:  mask = 25'b0111111111111111111111110;
            5'd7:  mask = 25'b1111111111111111111111111;
            5'd8:  mask = 25'b1111111111111111111111111;
            5'd9:  mask = 25'b1111111111111111111111111;
            5'd10: mask = 25'b1111111111111111111111111;
            5'd11: mask = 25'b1111111111111111111111111;
            5'd12: mask = 25'b1111111111111111111111111;
            5'd13: mask = 25'b1111111111111111111111111;
            5'd14: mask = 25'b1111111111111111111111111;
            5'd15: mask = 25'b1111111111111111111111111;
            5'd16: mask = 25'b1111111111111111111111111;
            5'd17: mask = 25'b1111111111111111111111111;
            5'd18: mask = 25'b0111111111111111111111110;
            5'd19: mask = 25'b0011111111111111111111100;
            5'd20: mask = 25'b0001111111111111111111000;
            5'd21: mask = 25'b0000111111111111111110000;
            5'd22: mask = 25'b0000011111111111111100000;
            5'd23: mask = 25'b0000001111111111111000000;
            5'd24: mask = 25'b0000000111111111110000000;
            default: mask = 25'd0;
        endcase
        if(col < 25) valid = mask[col];
        else valid = 0;
    end
endmodule

module button_display(
    input [9:0] x,
    input [9:0] y,
    input [5:0] text_length,
    input [500:0] text_info,
    input [11:0] text_color,
    input [11:0] button_color,
    input [9:0] h_cnt,
    input [9:0] v_cnt,
    output reg valid,
    output reg [3:0] vgaRed,
    output reg [3:0] vgaGreen,
    output reg [3:0] vgaBlue
);
    parameter text_width = 10'd8;
    parameter space_width = 10'd2;
    parameter height = 10'd16;// + space_width * 2;
    
    reg [9:0] width;
    
    reg [9:0] col;
    reg [9:0] ph;
    
    reg [10:0] addr;
    wire [0:7] data;
    ascii_rom char(
        .addr(addr),
        .data(data)
    );
    
    always @(*) begin
        width = text_length * (text_width + space_width) + space_width;
        if((v_cnt>>1) < y || (v_cnt>>1) > y + height) valid = 0;
        else if((h_cnt>>1) < x || (h_cnt>>1) > x + width) valid = 0;
        else begin
            valid = 1;
            if((v_cnt>>1) <= y + space_width || (v_cnt>>1) + space_width >= y + height) {vgaRed, vgaGreen, vgaBlue} = button_color;
            else if((h_cnt>>1) <= x + space_width || (h_cnt>>1) + space_width >= x + width) {vgaRed, vgaGreen, vgaBlue} = button_color;
            else begin
                ph = ((h_cnt>>1) - x - space_width) % (text_width + space_width);
                if(ph >= text_width) {vgaRed, vgaGreen, vgaBlue} = button_color;
                else begin
                    col = ((h_cnt>>1) - x - space_width) / (text_width + space_width);
                    addr[3:0] = (v_cnt>>1) - y - space_width;
                    // addr[10:4] = text_info[(col + 1) * 7 - 1 : col * 7];
                    addr[4]  = text_info[col * 7 + 0];
                    addr[5]  = text_info[col * 7 + 1];
                    addr[6]  = text_info[col * 7 + 2];
                    addr[7]  = text_info[col * 7 + 3];
                    addr[8]  = text_info[col * 7 + 4];
                    addr[9]  = text_info[col * 7 + 5];
                    addr[10] = text_info[col * 7 + 6];
                    {vgaRed, vgaGreen, vgaBlue} = (data[ph] == 1'b1 ? text_color : button_color);
                end
            end
        end
    end
endmodule

module pixel_gen(
    input clk,
    input rst,
    input [1:0] scene,
    input [1:0] menu_btn_select,
    input [62:0] piece,
    input [62:0] color,
    input [9:0] h_cnt,
    input [9:0] v_cnt,
    input valid,
    output reg [3:0] vgaRed,
    output reg [3:0] vgaGreen,
    output reg [3:0] vgaBlue
);
    // scene
    parameter MENU = 2'd0;
    parameter GAME = 2'd1;
    // game mode
    parameter PVP = 2'd0;
    parameter PVE = 2'd1;
    parameter EVP = 2'd2;
    // colors
    parameter COLOR_BLACK = 12'h0;
    parameter COLOR_WHITE = 12'hfff;
    parameter COLOR_RED = 12'hf00;
    parameter COLOR_GREEN = 12'h0f0;
    parameter COLOR_BLUE = 12'h00f;
    parameter COLOR_YELLOW = 12'hff0;
    parameter COLOR_ORANGE = 12'hfa0;
    parameter COLOR_BROWN = 12'h432;
    
    reg [1:0] img_select;
    reg [10:0] index;
    parameter BOARD = 2'd0;
    parameter RED = 2'd1;
    parameter BLUE = 2'd2;
    
    reg [16:0] pixel_addr;
    wire [11:0] data0, data1, data2;
    wire [11:0] pixel0, pixel1, pixel2;
    
    reg [4:0] row, col;
    
    reg [4:0] pv, ph;
    wire in_circle;
    circle_display circle(
        .row(pv),
        .col(ph),
        .valid(in_circle)
    );
    
    wire in_title_button;
    wire [11:0] title_color;
    button_display title_button(
        .x(100),
        .y(50),
        .text_length(9),
        .text_info(63'b0110100_0101101_1010100_1000011_1000101_1001110_1001110_1001111_1000011), // CONNECT-4
        .text_color(COLOR_YELLOW),
        .button_color(COLOR_RED),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in_title_button),
        .vgaRed(title_color[11:8]),
        .vgaGreen(title_color[7:4]),
        .vgaBlue(title_color[3:0])
    );
    
    reg button_light;
    
    wire in_pvp_button_1;
    wire [11:0] pvp_color_1;
    button_display pvp_button_1(
        .x(160 - 26),
        .y(100),
        .text_length(3),
        .text_info(21'b1010000_1010110_1010000), // PVP
        .text_color(COLOR_RED),
        .button_color(COLOR_ORANGE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in_pvp_button_1),
        .vgaRed(pvp_color_1[11:8]),
        .vgaGreen(pvp_color_1[7:4]),
        .vgaBlue(pvp_color_1[3:0])
    );
    wire in_pvp_button_2;
    wire [11:0] pvp_color_2;
    button_display pvp_button_2(
        .x(160 - 26),
        .y(100),
        .text_length(3),
        .text_info(21'b1010000_1010110_1010000), // PVP
        .text_color(COLOR_BLUE),
        .button_color(COLOR_ORANGE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in_pvp_button_2),
        .vgaRed(pvp_color_2[11:8]),
        .vgaGreen(pvp_color_2[7:4]),
        .vgaBlue(pvp_color_2[3:0])
    );
    wire in_pvp_button;
    assign in_pvp_button = (in_pvp_button_1 && in_pvp_button_2);
    
    wire in_pve_button_1;
    wire [11:0] pve_color_1;
    button_display pve_button_1(
        .x(160 - 26),
        .y(130),
        .text_length(3),
        .text_info(21'b1000101_1010110_1010000), // PVE
        .text_color(COLOR_RED),
        .button_color(COLOR_ORANGE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in_pve_button_1),
        .vgaRed(pve_color_1[11:8]),
        .vgaGreen(pve_color_1[7:4]),
        .vgaBlue(pve_color_1[3:0])
    );
    wire in_pve_button_2;
    wire [11:0] pve_color_2;
    button_display pve_button_2(
        .x(160 - 26),
        .y(130),
        .text_length(3),
        .text_info(21'b1000101_1010110_1010000), // PVE
        .text_color(COLOR_BLUE),
        .button_color(COLOR_ORANGE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in_pve_button_2),
        .vgaRed(pve_color_2[11:8]),
        .vgaGreen(pve_color_2[7:4]),
        .vgaBlue(pve_color_2[3:0])
    );
    wire in_pve_button;
    assign in_pve_button = (in_pve_button_1 && in_pve_button_2);
    
    wire in_evp_button_1;
    wire [11:0] evp_color_1;
    button_display evp_button_1(
        .x(160 - 26),
        .y(160),
        .text_length(3),
        .text_info(21'b1010000_1010110_1000101), // EVP
        .text_color(COLOR_RED),
        .button_color(COLOR_ORANGE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in_evp_button_1),
        .vgaRed(evp_color_1[11:8]),
        .vgaGreen(evp_color_1[7:4]),
        .vgaBlue(evp_color_1[3:0])
    );
    wire in_evp_button_2;
    wire [11:0] evp_color_2;
    button_display evp_button_2(
        .x(160 - 26),
        .y(160),
        .text_length(3),
        .text_info(21'b1010000_1010110_1000101), // EVP
        .text_color(COLOR_BLUE),
        .button_color(COLOR_ORANGE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in_evp_button_2),
        .vgaRed(evp_color_2[11:8]),
        .vgaGreen(evp_color_2[7:4]),
        .vgaBlue(evp_color_2[3:0])
    );
    wire in_evp_button;
    assign in_evp_button = (in_evp_button_1 && in_evp_button_2);
    
    // Label 1~9
    wire in1, in2, in3, in4, in5, in6, in7, in8, in9;
    wire [11:0] c1, c2, c3, c4, c5, c6, c7, c8, c9;
    button_display one(
        .x(45-2),
        .y(10),
        .text_length(1),
        .text_info(7'b0110001), // 1
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in1),
        .vgaRed(c1[11:8]),
        .vgaGreen(c1[7:4]),
        .vgaBlue(c1[3:0])
    );
    button_display two(
        .x(75-4),
        .y(10),
        .text_length(1),
        .text_info(7'b0110010), // 2
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in2),
        .vgaRed(c2[11:8]),
        .vgaGreen(c2[7:4]),
        .vgaBlue(c2[3:0])
    );
    button_display three(
        .x(105-6),
        .y(10),
        .text_length(1),
        .text_info(7'b0110011), // 3
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in3),
        .vgaRed(c3[11:8]),
        .vgaGreen(c3[7:4]),
        .vgaBlue(c3[3:0])
    );
    button_display four(
        .x(135-8),
        .y(10),
        .text_length(1),
        .text_info(7'b0110100), // 4
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in4),
        .vgaRed(c4[11:8]),
        .vgaGreen(c4[7:4]),
        .vgaBlue(c4[3:0])
    );
    button_display five(
        .x(165-10),
        .y(10),
        .text_length(1),
        .text_info(7'b0110101), // 5
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in5),
        .vgaRed(c5[11:8]),
        .vgaGreen(c5[7:4]),
        .vgaBlue(c5[3:0])
    );
    button_display six(
        .x(195-12),
        .y(10),
        .text_length(1),
        .text_info(7'b0110110), // 6
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in6),
        .vgaRed(c6[11:8]),
        .vgaGreen(c6[7:4]),
        .vgaBlue(c6[3:0])
    );
    button_display seven(
        .x(225-14),
        .y(10),
        .text_length(1),
        .text_info(7'b0110111), // 7
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in7),
        .vgaRed(c7[11:8]),
        .vgaGreen(c7[7:4]),
        .vgaBlue(c7[3:0])
    );
    button_display eight(
        .x(255-16),
        .y(10),
        .text_length(1),
        .text_info(7'b0111000), // 8
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in8),
        .vgaRed(c8[11:8]),
        .vgaGreen(c8[7:4]),
        .vgaBlue(c8[3:0])
    );
    button_display nine(
        .x(285-18),
        .y(10),
        .text_length(1),
        .text_info(7'b0111001), // 9
        .text_color(COLOR_WHITE),
        .button_color(COLOR_BLUE),
        .h_cnt(h_cnt),
        .v_cnt(v_cnt),
        .valid(in9),
        .vgaRed(c9[11:8]),
        .vgaGreen(c9[7:4]),
        .vgaBlue(c9[3:0])
    );
    
    // constants
    parameter SCREEN_HEIGHT = 10'd240;
    parameter SCREEN_WIDTH = 10'd320;
    parameter BOARD_HEIGHT = 10'd7;
    parameter BOARD_WIDTH = 10'd9;
    parameter BETWEEN = 10'd3;
    parameter PIECE_WIDTH = 10'd25;
    parameter LEFT = 10'd35;
    parameter TOP = 10'd30;
    parameter RIGHT = SCREEN_WIDTH - LEFT - (BOARD_WIDTH * (BETWEEN+PIECE_WIDTH) + BETWEEN);
    parameter DOWN = SCREEN_HEIGHT - TOP - (BOARD_HEIGHT * (BETWEEN+PIECE_WIDTH) + BETWEEN);
    always @(*) begin
        if(!valid) {vgaRed, vgaGreen, vgaBlue} = COLOR_BLACK;
        else if(scene == MENU) begin
            // Draw Menu
            pixel_addr = {9'b0, (v_cnt>>1)} * SCREEN_WIDTH + (h_cnt>>1);
            if(in_pvp_button) {vgaRed, vgaGreen, vgaBlue} = (menu_btn_select == PVP && button_light ? pvp_color_2 : pvp_color_1);
            else if(in_pve_button) {vgaRed, vgaGreen, vgaBlue} = (menu_btn_select == PVE && button_light ? pve_color_2 : pve_color_1);
            else if(in_evp_button) {vgaRed, vgaGreen, vgaBlue} = (menu_btn_select == EVP && button_light ? evp_color_2 : evp_color_1);
            else if(in_title_button) {vgaRed, vgaGreen, vgaBlue} = title_color;
            else {vgaRed, vgaGreen, vgaBlue} = COLOR_YELLOW;
        end
        else if(scene == GAME) begin
            // Draw Game Board
            pixel_addr = {9'b0, (v_cnt>>1)} * SCREEN_WIDTH + (h_cnt>>1);
            if((v_cnt>>1) <= TOP || (v_cnt>>1)+DOWN >= SCREEN_HEIGHT) begin
                if(in1) {vgaRed, vgaGreen, vgaBlue} = c1;
                else if(in2) {vgaRed, vgaGreen, vgaBlue} = c2;
                else if(in3) {vgaRed, vgaGreen, vgaBlue} = c3;
                else if(in4) {vgaRed, vgaGreen, vgaBlue} = c4;
                else if(in5) {vgaRed, vgaGreen, vgaBlue} = c5;
                else if(in6) {vgaRed, vgaGreen, vgaBlue} = c6;
                else if(in7) {vgaRed, vgaGreen, vgaBlue} = c7;
                else if(in8) {vgaRed, vgaGreen, vgaBlue} = c8;
                else if(in9) {vgaRed, vgaGreen, vgaBlue} = c9;
                else {vgaRed, vgaGreen, vgaBlue} = COLOR_BLACK;
            end
            else if((h_cnt>>1) <= LEFT || (h_cnt>>1)+RIGHT >= SCREEN_WIDTH) begin
                {vgaRed, vgaGreen, vgaBlue} = COLOR_BLACK;
            end
            else begin
                if(((v_cnt>>1)-TOP)  % (PIECE_WIDTH+BETWEEN) < BETWEEN ||
                   ((h_cnt>>1)-LEFT) % (PIECE_WIDTH+BETWEEN) < BETWEEN) begin
                   {vgaRed, vgaGreen, vgaBlue} = COLOR_BROWN;
                end
                else begin
                    row = ((v_cnt>>1)-TOP) / (PIECE_WIDTH+BETWEEN);
                    col = ((h_cnt>>1)-LEFT) / (PIECE_WIDTH+BETWEEN);
                    index = {4'b0, row} * BOARD_WIDTH + col;
                    pv = ((v_cnt>>1)-TOP)  - (row * (PIECE_WIDTH+BETWEEN)) - BETWEEN;
                    ph = ((h_cnt>>1)-LEFT) - (col * (PIECE_WIDTH+BETWEEN)) - BETWEEN;
                    {vgaRed, vgaGreen, vgaBlue} = (in_circle == 0 ? COLOR_BROWN : (piece[index] == 0 ? COLOR_BLACK : (color[index] == 0 ? COLOR_RED : COLOR_YELLOW)));
                end
            end
            // {vgaRed, vgaGreen, vgaBlue} = (img_select == BOARD ? pixel0 : COLOR_RED); 
        end
    end
    
    wire clk_d;
    ui_clock_divider #(25) cd(clk, rst, clk_d);
    
    always @(posedge clk) begin
        if(rst) button_light <= 0;
        else if(clk_d) button_light <= button_light ^ 1'b1;
    end
endmodule
