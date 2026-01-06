//From given vga_controller code, edited a bit to make more clear
module output_RGB (final_pixel, on_screen, VGA_R, VGA_G, VGA_B);
	input [8:0] final_pixel;
	input on_screen;
	output reg [7:0] VGA_R, VGA_G, VGA_B;
	
	parameter COLOR_DEPTH  = 9;
	parameter BITS_PER_RGB = COLOR_DEPTH/3;
    integer index;
    integer sub_index;
    

    // This combinational block converts the 9-bit final_pixel to 24-bit VGA_R,G,B
    always @(final_pixel or on_screen)
    begin       
        VGA_R = 8'b0;
        VGA_G = 8'b0;
        VGA_B = 8'b0;
            for (index = 8-BITS_PER_RGB; index >= 0; index = index - BITS_PER_RGB)
            begin
                for (sub_index = BITS_PER_RGB - 1; sub_index >= 0; sub_index = sub_index - 1)
                begin
                    VGA_R[sub_index+index] = on_screen & final_pixel[sub_index + BITS_PER_RGB*2];
                    VGA_G[sub_index+index] = on_screen & final_pixel[sub_index + BITS_PER_RGB];
                    VGA_B[sub_index+index] = on_screen & final_pixel[sub_index];
                end
            end 
    end
	 endmodule
	 