module human_policy(is_press, number, enable, piece, color, valid, step);
    input is_press;
    input [3 : 0] number;
    input enable;
    input [62 : 0] piece, color;
    output reg [3 : 0] step;
    output reg valid;
    always @(*) begin
        if(enable) begin
            if(is_press && piece[number] == 0) begin
                step = number;
                valid = 1;
            end
            else begin
                step = step;
                valid = valid;
            end
        end
        else begin
            step = 0;
            valid = 0;
        end
    end
    
endmodule
