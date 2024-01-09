`timescale 1ns / 1ps

module TOP(
    input clk, 
    input rst, 
    inout wire PS2_CLK, 
    inout wire PS2_DATA, 
    output [6 : 0] seven_segment, 
    output [3 : 0] on,
    output [3 : 0] vgaRed, 
    output [3 : 0] vgaGreen, 
    output [3 : 0] vgaBlue, 
    output hsync, 
    output vsync
);
    
    //game wire
    wire [62 : 0] piece, color;
    wire [1 : 0] result;
    //keyboard wire
    wire is_press, up, down, left, right, enter;
    wire [3 : 0] number;
    
    //scene
    parameter MENU = 2'd0;
    parameter GAME = 2'd1;
    reg [1 : 0] current_scene, next_scene;
    //gamemode
    parameter PVP = 2'd0;
    parameter PVE = 2'd1;
    parameter EVP = 2'd2;
    
    reg [1:0] menu_btn_select;
    reg [1:0] next_menu_btn_select;
    
    always @(posedge clk) begin
        if(rst) menu_btn_select <= PVP;
        else menu_btn_select <= next_menu_btn_select;
    end
    
    always @(*) begin
        if(menu_btn_select == PVP) begin
            if(down) next_menu_btn_select = PVE;
            else next_menu_btn_select = menu_btn_select;
        end
        else if(menu_btn_select == PVE) begin
            if(up) next_menu_btn_select = PVP;
            else if(down) next_menu_btn_select = EVP;
            else next_menu_btn_select = menu_btn_select;
        end
        else if(menu_btn_select == EVP) begin
            if(up) next_menu_btn_select = PVE;
            else next_menu_btn_select = menu_btn_select;
        end
    end
    
    game connect4(clk, rst, is_press, number, current_scene == GAME, PVP, piece, color, result);
    display dis(clk, rst, 4, result, seven_segment, on);
    press kb(clk, rst, PS2_CLK, PS2_DATA, is_press, number, up, down, left, right, enter);
    game_ui gui(clk, rst, current_scene, menu_btn_select, piece, color, vgaRed, vgaGreen, vgaBlue, hsync, vsync);
    
    always @(posedge clk) begin
        if(rst) begin
            current_scene <= MENU;
        end
        else begin
            current_scene <= next_scene;
        end
    end
    always @(*) begin
        if(current_scene == MENU) begin
            if(enter) begin
                next_scene = GAME;
            end
            else begin
                next_scene = MENU;
            end
        end
        else begin 
            if(enter && result != 0) begin
                next_scene = MENU;
            end
            else begin
                next_scene = GAME;
            end
        end
    end

endmodule
