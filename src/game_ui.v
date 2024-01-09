module game_ui(
   input clk,
   input rst,
   input [1:0] scene,
   input [1:0] menu_btn_select,
   input [62 : 0] piece,
   input [62 : 0] color,
   output [3:0] vgaRed,
   output [3:0] vgaGreen,
   output [3:0] vgaBlue,
   output hsync,
   output vsync
);
    wire clk_25MHz;
    wire valid;
    wire [9:0] h_cnt; //640
    wire [9:0] v_cnt; //480

    ui_clock_divider #(2) clk_wiz_0_inst(
      .clk(clk),
      .reset(rst),
      .clk_d(clk_25MHz)
    );

   pixel_gen pixel_gen_inst(
       .clk(clk_25MHz),
       .rst(rst),
       .scene(scene),
       .menu_btn_select(menu_btn_select),
       .piece(piece),
       .color(color),
       .h_cnt(h_cnt),
       .v_cnt(v_cnt),
       .valid(valid),
       .vgaRed(vgaRed),
       .vgaGreen(vgaGreen),
       .vgaBlue(vgaBlue)
    );

    vga_controller vga_inst(
      .pclk(clk_25MHz),
      .reset(rst),
      .hsync(hsync),
      .vsync(vsync),
      .valid(valid),
      .h_cnt(h_cnt),
      .v_cnt(v_cnt)
    );
      
endmodule
