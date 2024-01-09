module play (
    input enable,
    input [62 : 0] piece,  // Assuming a 6x8 game board
    input [62 : 0] color,  // Assuming a 6x8 game board
    input [3 : 0] column,
    input mark,
    output reg [62 : 0] new_piece,
    output reg [62 : 0] new_color
);

    parameter rows = 7, columns = 9;  // Assuming 0 represents an empty cell
    
    always @(*) begin
        if(enable) begin
            new_piece = piece;
            new_color = color;
            if(piece[column + 6 * columns] == 0) begin
                new_piece[column + 6 * columns] = 1;
                new_color[column + 6 * columns] = mark;
            end
            else if(piece[column + 5 * columns] == 0) begin
                new_piece[column + 5 * columns] = 1;
                new_color[column + 5 * columns] = mark;
            end
            else if(piece[column + 4 * columns] == 0) begin
                new_piece[column + 4 * columns] = 1;
                new_color[column + 4 * columns] = mark;
            end
            else if(piece[column + 3 * columns] == 0) begin
                new_piece[column + 3 * columns] = 1;
                new_color[column + 3 * columns] = mark;
            end
            else if(piece[column + 2 * columns] == 0) begin
                new_piece[column + 2 * columns] = 1;
                new_color[column + 2 * columns] = mark;
            end
            else if(piece[column + 1 * columns] == 0) begin
                new_piece[column + 1 * columns] = 1;
                new_color[column + 1 * columns] = mark;
            end
            else if(piece[column + 0 * columns] == 0) begin
                new_piece[column + 0 * columns] = 1;
                new_color[column + 0 * columns] = mark;
            end
        end
        else begin
            new_piece = piece;
            new_color = color;
        end
    end
endmodule

module is_win(
    input [62 : 0] piece,  // Adjust the size according to your actual board configuration
    input [62 : 0] color,  // Adjust the size according to your actual board configuration
    input [3 : 0] column,
    input mark,
    output reg win
);
    parameter rows = 7, columns = 9, inarow = 4;  // Assuming 0 represents an empty cell
    reg [3 : 0] row;
    reg [3 : 0] count [6 : 0];  // Assuming 7 directions to check

    // Find the minimum row for the given column
    always @(*) begin
        if(piece[column + 0 * columns] == 1 && color[column + 0 * columns] == mark) begin
            row = 0;
        end
        else if(piece[column + 1 * columns] == 1 && color[column + 1 * columns] == mark) begin
            row = 1;
        end
        else if(piece[column + 2 * columns] == 1 && color[column + 2 * columns] == mark) begin
            row = 2;
        end
        else if(piece[column + 3 * columns] == 1 && color[column + 3 * columns] == mark) begin
            row = 3;
        end
        else if(piece[column + 4 * columns] == 1 && color[column + 4 * columns] == mark) begin
            row = 4;
        end
        else if(piece[column + 5 * columns] == 1 && color[column + 5 * columns] == mark) begin
            row = 5;
        end
        else begin
            row = 6;
        end
    end
    //DOWN
    always @(*) begin
        if(row + 3 < rows &&
            piece[(row + 1) * columns + column] == 1 && color[(row + 1) * columns + column] == mark &&
            piece[(row + 2) * columns + column] == 1 && color[(row + 2) * columns + column] == mark &&
            piece[(row + 3) * columns + column] == 1 && color[(row + 3) * columns + column] == mark)
            count[0] = 3;
        else if(row + 2 < rows &&
            piece[(row + 1) * columns + column] == 1 && color[(row + 1) * columns + column] == mark &&
            piece[(row + 2) * columns + column] == 1 && color[(row + 2) * columns + column] == mark)
            count[0] = 2;
        else if(row + 1 < rows && 
            piece[(row + 1) * columns + column] == 1 && color[(row + 1) * columns + column] == mark)
            count[0] = 1;
        else
            count[0] = 0;
    end
    //LEFT
    always @(*) begin
        if(column >= 3 &&
            piece[row * columns + column - 1] == 1 && color[row * columns + column - 1] == mark &&
            piece[row * columns + column - 2] == 1 && color[row * columns + column - 2] == mark &&
            piece[row * columns + column - 3] == 1 && color[row * columns + column - 3] == mark)
            count[1] = 3;
        else if(column >= 2 &&
            piece[row * columns + column - 1] == 1 && color[row * columns + column - 1] == mark &&
            piece[row * columns + column - 2] == 1 && color[row * columns + column - 2] == mark)
            count[1] = 2;
        else if(column >= 1 &&
            piece[row * columns + column - 1] == 1 && color[row * columns + column - 1] == mark)
            count[1] = 1;
        else
            count[1] = 0;
    end
    //RIGHT
    always @(*) begin
        if(column + 3 < columns &&
            piece[row * columns + column + 1] == 1 && color[row * columns + column + 1] == mark &&
            piece[row * columns + column + 2] == 1 && color[row * columns + column + 2] == mark &&
            piece[row * columns + column + 3] == 1 && color[row * columns + column + 3] == mark)
            count[2] = 3;
        else if(column + 2 < columns &&
            piece[row * columns + column + 1] == 1 && color[row * columns + column + 1] == mark &&
            piece[row * columns + column + 2] == 1 && color[row * columns + column + 2] == mark)
            count[2] = 2;
        else if(column + 1 < columns &&
            piece[row * columns + column + 1] == 1 && color[row * columns + column + 1] == mark)
            count[2] = 1;
        else
            count[2] = 0;
    end
    //left-up
    always @(*) begin
        if(column >= 3 && row >= 3 &&
            piece[(row - 1) * columns + column - 1] == 1 && color[(row - 1) * columns + column - 1] == mark &&
            piece[(row - 2) * columns + column - 2] == 1 && color[(row - 2) * columns + column - 2] == mark &&
            piece[(row - 3) * columns + column - 3] == 1 && color[(row - 3) * columns + column - 3] == mark)
            count[3] = 3;
        else if(column >= 2 && row >= 2 &&
            piece[(row - 1) * columns + column - 1] == 1 && color[(row - 1) * columns + column - 1] == mark &&
            piece[(row - 2) * columns + column - 2] == 1 && color[(row - 2) * columns + column - 2] == mark)
            count[3] = 2;
        else if(column >= 1 && row >= 1 &&
            piece[(row - 1) * columns + column - 1] == 1 && color[(row - 1) * columns + column - 1] == mark)
            count[3] = 1;
        else
            count[3] = 0;
    end
    //right-down
    always @(*) begin
        if(column + 3 < columns && row + 3 < rows &&
            piece[(row + 1) * columns + column + 1] == 1 && color[(row + 1) * columns + column + 1] == mark &&
            piece[(row + 2) * columns + column + 2] == 1 && color[(row + 2) * columns + column + 2] == mark &&
            piece[(row + 3) * columns + column + 3] == 1 && color[(row + 3) * columns + column + 3] == mark)
            count[4] = 3;
        else if(column + 2 < columns && row + 2 < rows &&
            piece[(row + 1) * columns + column + 1] == 1 && color[(row + 1) * columns + column + 1] == mark &&
            piece[(row + 2) * columns + column + 2] == 1 && color[(row + 2) * columns + column + 2] == mark)
            count[4] = 2;
        else if(column + 1 < columns && row + 1 < rows &&
            piece[(row + 1) * columns + column + 1] == 1 && color[(row + 1) * columns + column + 1] == mark)
            count[4] = 1;
        else
            count[4] = 0;
    end
    //right-up
    always @(*) begin
        if(column + 3 < columns && row >= 3 &&
            piece[(row - 1) * columns + column + 1] == 1 && color[(row - 1) * columns + column + 1] == mark &&
            piece[(row - 2) * columns + column + 2] == 1 && color[(row - 2) * columns + column + 2] == mark &&
            piece[(row - 3) * columns + column + 3] == 1 && color[(row - 3) * columns + column + 3] == mark)
            count[5] = 3;
        else if(column + 2 < columns && row >= 2 &&
            piece[(row - 1) * columns + column + 1] == 1 && color[(row - 1) * columns + column + 1] == mark &&
            piece[(row - 2) * columns + column + 2] == 1 && color[(row - 2) * columns + column + 2] == mark)
            count[5] = 2;
        else if(column + 1 < columns && row >= 1 &&
            piece[(row - 1) * columns + column + 1] == 1 && color[(row - 1) * columns + column + 1] == mark)
            count[5] = 1;
        else
            count[5] = 0;
    end
    //left-down
    always @(*) begin
        if(column >= 3 && row + 3 < rows &&
            piece[(row + 1) * columns + column - 1] == 1 && color[(row + 1) * columns + column - 1] == mark &&
            piece[(row + 2) * columns + column - 2] == 1 && color[(row + 2) * columns + column - 2] == mark &&
            piece[(row + 3) * columns + column - 3] == 1 && color[(row + 3) * columns + column - 3] == mark)
            count[6] = 3;
        else if(column >= 2 && row + 2 < rows &&
            piece[(row + 1) * columns + column - 1] == 1 && color[(row + 1) * columns + column - 1] == mark &&
            piece[(row + 2) * columns + column - 2] == 1 && color[(row + 2) * columns + column - 2] == mark)
            count[6] = 2;
        else if(column >= 1 && row + 1 < rows &&
            piece[(row + 1) * columns + column - 1] == 1 && color[(row + 1) * columns + column - 1] == mark)
            count[6] = 1;
        else
            count[6] = 0;
    end

    // Check for win
    always @(*) begin
        win = (count[0] >= inarow - 1) || (count[1] + count[2] >= inarow - 1) || (count[3] + count[4] >= inarow - 1) || (count[5] + count[6] >= inarow - 1);
    end

endmodule


module is_tie(
    input [62 : 0] piece,  // Assuming a 1D representation of the board
    output tie
);

    assign tie =  (piece[0] != 0 && piece[1] != 0 && piece[2] != 0 && piece[3] != 0 && piece[4] != 0 && piece[5] != 0 && piece[6] != 0 && piece[7] != 0 && piece[8] != 0);

endmodule

module check_finish_and_score(
    input [62 : 0] piece,
    input [62 : 0] color,
    input [3 : 0] column,
    input mark,
    output reg game_finished,
    output reg [1 : 0] score
);

    // Assuming is_win and is_tie are implemented elsewhere
    wire win;
    wire tie;

    is_win win_check(piece, color, column, mark, win);
    is_tie tie_check(piece, tie);

    always @(*) begin
        if (win) begin
            game_finished = 1;
            score = 2;
        end else if (tie) begin
            game_finished = 1;
            score = 1;
        end else begin
            game_finished = 0;
            score = 0;
        end
    end

endmodule
