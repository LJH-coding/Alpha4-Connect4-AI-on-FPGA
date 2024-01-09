module Clock_Divider (clk, target, dclk);
    input clk;
    input [31 : 0] target;
    output dclk;
    reg [31 : 0] cnt = 0;
    reg dclk;
    wire clk;
    
    always @(posedge clk) begin
        if(cnt < target) begin
            dclk <= 0;
            cnt <= cnt + 1;
        end
        else begin
            dclk <= 1;
            cnt <= 0;
        end
    end
endmodule

module ui_clock_divider #(parameter n = 2)(clk, reset, clk_d);
	input clk;
	input reset;
	output clk_d;
	reg [n-1:0] count;
	wire [n-1:0] next_count;
	
	always @(posedge clk) begin
		count <= next_count;
	end
	
	assign next_count = count + 1;
	assign clk_d = count[n - 1];
endmodule
