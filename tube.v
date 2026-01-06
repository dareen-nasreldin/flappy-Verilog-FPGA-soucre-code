module tube (
    input wire resetn,
    input wire Clock, 
    input wire in_play,  // Resets when not in PLAY state
    
    output wire [10:0] tube_x, // The tube's current X position
    output wire [8:0] gap_y   // The Y position of the *center* of the gap
);
//X position has to be signed so we can go to the negatives when identifying
//when the tube goes past the screen to the left.
    parameter  SCREEN_WIDTH= 640;
    parameter SCREEN_HEIGHT= 480;
    parameter TUBE_WIDTH = 80; 
 
    reg [10:0] x_pos;
    reg [8:0] y_gap_center;
		
	wire [7:0] random_val;
    randomNum #(.INITIAL_SEED(16'h14)) u_rand (
	    .reset_n(resetn),
	    .clk(Clock),
	    .random_val(random_val) 
    );
    // Set initial gap position so no need to reset
    initial y_gap_center = 120 + random_val;
    
    assign tube_x = x_pos;
    assign gap_y = y_gap_center;

    // This counter slows down the movement
    reg [16:0] move_counter;
    parameter MOVE_SPEED_DIVIDER = 17'd250000; 

    always @(posedge Clock or negedge resetn) begin
        if (!resetn) begin
            // Reset to starting position (off-screen to the right)
            x_pos <= SCREEN_WIDTH + TUBE_WIDTH; 
            y_gap_center <= 120 + random_val; // <-- Use correct wire name
            move_counter <= 0;
            
        end else begin // This code only runs if (Resetn=1)
            if(!in_play) begin
            // Reset to starting position (off-screen to the right)
                x_pos <= SCREEN_WIDTH + TUBE_WIDTH; 
                y_gap_center <= 120 + random_val; // <-- Use correct wire name
                move_counter <= 0;
			end else begin // This code runs if (Resetn=1) AND (in_play=1)
                // Increment the speed counter
                if (move_counter == MOVE_SPEED_DIVIDER - 1) begin
                    move_counter <= 0;
                
                // Check if the right edge of the tube has gone past the left side of the screen
                    if (x_pos <=0) begin
                        x_pos <= SCREEN_WIDTH + TUBE_WIDTH; // Reset to right side                  
                        // Set gap to a new random value
                        y_gap_center <= 120 + random_val; // <-- Use correct wire name
                    
                    end else begin //did not go past left side
                        // Move 1 pixel to the left
                        x_pos <= x_pos - 1;
                    end
                end else begin
                    move_counter <= move_counter + 1;
                end
	        end
        end
    end
endmodule
