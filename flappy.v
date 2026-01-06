module flappy (
    input wire Resetn, 
    input wire Clock,
    input wire flap_up,
	 input wire flap_down, 
    input wire in_play,  
    
    output wire [9:0] flappy_x,
    output wire [8:0] flappy_y 
);
    parameter nX = 10;
    parameter nY = 9;
    parameter Screen_Width = 640;
    parameter Screen_Height = 480;

    // --- flappy Position ---
    parameter start_x = 10'd100; 
    parameter start_y = 9'd240; 
    
    reg [9:0] x_pos;
    reg [8:0] y_pos;

    assign flappy_x = x_pos;
    assign flappy_y = y_pos;

    // This counter slows down the movement
    reg [17:0] move_counter; 
    parameter MOVE_SPEED_DIVIDER = 18'd500000; 
    parameter flappy_height = 48;

    always @(posedge Clock or negedge Resetn) begin
        if (!Resetn) begin
            // Reset to starting position
            x_pos <= start_x;
            y_pos <= start_y;
            move_counter <= 0;
            
        end else begin // This code only runs if (Resetn=1) AND (is_playing=1)
            if (!in_play) begin
            // Reset to starting position
            x_pos <= start_x;
            y_pos <= start_y;
            move_counter <= 0;
            
				end
				
				
            // Increment the speed counter
            if (move_counter == MOVE_SPEED_DIVIDER - 1)
                move_counter <= 0;
            else
                move_counter <= move_counter + 1;
					 
            if (move_counter == 0) begin
                if (flap_up) begin
                    if (y_pos > 0) // Boundary check (top)
                        y_pos <= y_pos - 1;
                end 
                else if (flap_down) begin
                    if (y_pos < (Screen_Height - flappy_height)) // Boundary check (bottom)
                        y_pos <= y_pos + 1;
                end
            end
            
            x_pos <= start_x; // X is always constant
        end
    end

endmodule
