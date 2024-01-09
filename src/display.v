module Seven_Segment(rd, out);
    input [3 : 0] rd;
    output [6 : 0] out;
    assign out[0] = (rd == 1 || rd == 4 || rd == 11 || rd == 13);
    assign out[1] = (rd == 5 || rd == 6 || rd == 11 || rd == 12 || rd == 14 || rd == 15);
    assign out[2] = (rd == 2 || rd == 12 || rd == 14 || rd == 15);
    assign out[3] = (rd == 1 || rd == 4 || rd == 7 || rd == 10 || rd == 15);
    assign out[4] = (rd == 1 || rd == 3 || rd == 4 || rd == 5 || rd == 7 || rd == 9);
    assign out[5] = (rd == 1 || rd == 2 || rd == 3 || rd == 7 || rd == 13);
    assign out[6] = (rd == 0 || rd == 1 || rd == 7 || rd == 12); 
endmodule

module display(clk, rst, digit, nums,  out, on);
    input clk, rst;
    input [2 : 0] digit;
    input [15 : 0] nums;
    output [6 : 0] out;
    output [3 : 0] on;
    reg [3 : 0] on;
    wire [6 : 0] out;
    reg [1 : 0] cur, nxt;
    wire dclk;
    Clock_Divider div(.clk(clk), .target(100000), .dclk(dclk));
    wire [3 : 0] number [3 : 0];
    assign number[0] = nums[3 : 0];
    assign number[1] = nums[7 : 4];
    assign number[2] = nums[11 : 8];
    assign number[3] = nums[15 : 12];
    Seven_Segment ss(number[cur], out);
    always @(posedge clk) begin
        if(rst) begin
            cur <= 0;
        end
        else begin
            if(dclk) begin
                cur <= nxt;
            end
            else begin
                cur <= cur;
            end            
        end
    end
    
    always @(*) begin
        nxt <= (cur + 1)%digit;
        case(cur)
        2'b00:begin
            on = 4'b1110;
        end
        2'b01:begin
            on = 4'b1101;
        end
        2'b10:begin
            on = 4'b1011;
        end
        2'b11:begin
            on = 4'b0111;
        end
        endcase
    end
endmodule
