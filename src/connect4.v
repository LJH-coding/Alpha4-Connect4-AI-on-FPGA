`timescale 1ns / 1ps

module game(
    input clk, 
    input rst, 
    input is_press, 
    input [3 : 0] number, 
    input start, 
    input [1 : 0] mode, //0 pvp, 1 ai first, 2 human first
    output reg [62 : 0] piece, 
    output reg [62 : 0] color, 
    output [1 : 0] result // 0 not done, 1 tie, 2 first plyaer win, 3 second player win
);
    
    parameter MENU = 0, GAME = 1;
    parameter INIT = 1, POLICY = 2, PLAY = 3, CHECK = 4, SWITCH = 5, SHOW = 6;
    
    reg [3 : 0] current_state = INIT, next_state;

    reg [62 : 0] next_piece;
    reg [62 : 0] next_color;
    
    wire [62 : 0] new_piece, new_color;
    wire is_finish;
    wire [1 : 0] score;
    
    reg turn = 0, next_turn;
    
    wire [1 : 0] valid;
    wire [3 : 0] step [1 : 0];
    
    reg [3 : 0] current_step, next_step;
    reg current_finish, next_finish;
    reg [1 : 0] current_score, next_score;
    
    human_policy player1(is_press, number - 1, turn == 0 && current_state == POLICY, piece, color, valid[0], step[0]);
    human_policy player2(is_press, number - 1, turn == 1 && current_state == POLICY, piece, color, valid[1], step[1]);    
    //random_action ai2(clk, rst, turn == 1 && current_state == POLICY, piece, color, valid[1], step[1]);
    //montecarlo ai2(clk, rst, turn == 1 && current_state == POLICY, piece, color, turn, valid[1], step[1]);
    play pl(current_state == PLAY, piece, color, current_step, turn, new_piece, new_color);
    check_finish_and_score chk(piece, color, current_step, turn, is_finish, score);
    assign result = (is_finish ? (score == 1 ? 1 : turn == 0 ? 2 : 3) : 0);

    //chessboard FSM
     always @(posedge clk) begin
        if(rst) begin
            piece = 0;
            color = 0;
        end
        else begin
            piece = next_piece;
            color = next_color;
        end
    end
    always @(*) begin
        if(current_state == INIT) begin
            next_piece = 0;
            next_color = 0;
        end
        else if(current_state == PLAY) begin
            next_piece = new_piece;
            next_color = new_color;
        end
        else begin
            next_piece = piece;
            next_color = color;
        end
    end
    
    //gamestate FSM
    always @(posedge clk) begin
        if(rst) begin
            current_state = INIT;
        end
        else begin
            current_state = next_state;
        end
    end
    always @(*) begin
        if(current_state == INIT) begin
            if(start == 0) next_state = INIT;
            else next_state = POLICY;
        end
        else if(current_state == POLICY) begin
            if(valid[turn] == 0) begin
                next_state = POLICY;
            end
            else begin
                next_state = PLAY;
            end
        end
        else if(current_state == PLAY) begin
            next_state = CHECK;
        end
        else if(current_state == CHECK) begin
            if(is_finish == 0) begin
                next_state = SWITCH;
            end
            else begin
                next_state = SHOW;
            end
        end
        else if(current_state == SWITCH) begin
            next_state = POLICY;
        end
        else begin
            if(start == 1) begin
                next_state = SHOW;
            end
            else begin
                next_state = INIT;
            end
        end
    end
    
    //step FSM
    always @(posedge clk) begin
        if(rst) begin
            current_step = 0;
        end
        else begin
            current_step = next_step;
        end
    end
    always @(*) begin
        if(current_state == POLICY) begin
            if(valid[turn]) begin
                next_step = step[turn];
            end
            else begin
                next_step = current_step;
            end
        end
        else begin
            next_step = current_step;
        end
    end
   
    //turn FSM
    always @(posedge clk) begin
        if(rst) begin
            turn = 0;
        end
        else begin
            turn = next_turn;
        end
    end
    always @(*) begin
        if(current_state == INIT) begin
            next_turn = 0;
        end
        else if(current_state == SWITCH) begin
            next_turn = 1 - turn;
        end
        else begin
            next_turn = turn;
        end
    end
    
    //finish and score FSM
    always @(posedge clk) begin
        if(rst) begin
            current_finish = 0;
            current_score = 0;
        end
        else begin
            current_finish = next_finish;
            current_score = next_score;
        end
    end
    always @(*) begin
        if(current_state == INIT) begin
            next_score = 0;
            next_finish = 0;
        end
        else if(current_state == SHOW) begin
            next_finish = 1;
            next_score = score;
        end
        else begin
            next_finish = current_finish;
            next_score = current_score;
        end
    end

endmodule
