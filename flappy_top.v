module flappy_top (CLOCK_50, KEY, PS2_CLK, PS2_DAT, VGA_HS,VGA_VS, VGA_R, VGA_G,VGA_B,VGA_BLANK_N, VGA_SYNC_N, VGA_CLK, LEDR, HEX5, HEX4, HEX3, HEX2, HEX1, HEX0);
    input CLOCK_50;
    input [1:0] KEY;
    inout PS2_CLK, PS2_DAT;
    output VGA_HS, VGA_VS;
    
    output [7:0] VGA_R, VGA_G, VGA_B;
    output VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;
    output [7:0] LEDR;
    output [6:0] HEX5, HEX4, HEX3, HEX2, HEX1, HEX0;
    wire resetn = KEY[0];  // active-low reset
	
    parameter RESOLUTION = "640x480";
    parameter COLOR_DEPTH = 9;
    parameter nX = 10;
    parameter nY = 9;
    parameter SCREEN_HEIGHT = 480;
    parameter SCREEN_WIDTH = 640;
    

	//Game state FSM codes
	parameter START    = 2'd0;
	parameter PLAY     = 2'd1; 
	parameter GAMEOVER = 2'd2; 

	// Gamestate FSM Registers
	reg [1:0] game_state, game_state_next;
    
	// YC and XC from a counter in the VGA controller
	//which would be the registered for each pixel
	wire [9:0] XC; 
	wire [8:0] YC;
    
    // To identify the pixel either for background or flappy to 
    // output with the RGB (1-cycle delayed versions)
	reg [9:0] X;
	reg [8:0] Y;
    
    //For Score
    reg [6:0] score, high_score;
    wire score_pulse; // 1 pulse per tube passed
    
    // Connect gamestate to LEDs for debugging
	assign LEDR[1:0] = game_state;
	assign LEDR[7:2] = 6'b0;
//-------------------------PS/2 
    wire[7:0] last_data_received;
    PS2_Demo demo1 (CLOCK_50, KEY, PS2_CLK, PS2_DAT, last_data_received); 
    reg[25:0] space_timer;
	 parameter space_delay = 26'd12500000;
	 
	 
    reg space_signal, up_signal, down_signal;

    always@(*) begin
       case(last_data_received)
          8'h29: begin space_signal = 1; up_signal = 0; down_signal = 0; end // Spacebar
          8'h75: begin space_signal = 0; up_signal = 1; down_signal = 0; end // 'up'
          8'h72: begin space_signal = 0; up_signal = 0; down_signal = 1; end // 'down'
			 default: begin space_signal = 0; up_signal = 0; down_signal = 0; end
       endcase
    end
     
    reg  space_d,up_d,down_d; // delayed signals
    //Pulse of a spacebar
	wire space_pressed;
	assign space_pressed = space_signal & ~space_d;
    
    // Bird only flaps when in the GAME state
    wire flap_up   = up_signal && (game_state == PLAY);
    wire flap_down = down_signal && (game_state == PLAY);
// ---------------------END PS2

// Game State FSM (Combinatyional) logic where change the gamestate
    always @ (*) begin
        game_state_next = game_state; // Default

           case (game_state)
              START:     if (space_pressed && space_timer == 0) 
			game_state_next = PLAY;
              PLAY:      if ( (flappy_y <= 0) || (flappy_y  + 48 >= (SCREEN_HEIGHT - FLAPPY_HEIGHT)) || collision_detected )
			game_state_next = GAMEOVER;
              GAMEOVER:  if (space_pressed && space_timer == 0)
			game_state_next = START;
           endcase

    end

//----------------------------------------------------------
 //------------------------Game staet FSM or what we do at each gamesatet------------
   always @(posedge CLOCK_50 or negedge resetn) begin
		if (!resetn) begin
            game_state <= START;
            space_d <= 7'd0;
				Y <= 0;
            X <= 0;
            score <= 7'd0;
            high_score <= 7'd0;
            tube_x_prev <= 10'd0;
				space_timer <= 0;
        end
        else begin
            // latch the key 
            space_d <= space_signal;            
            // update game state
            game_state <= game_state_next;
            X <= XC;
            Y <= YC;
				//update tube x previous so we can detect passing flappy
            tube_x_prev <= tube_x;
				
				if(game_state != game_state_next) begin
					space_timer <= space_delay;
				end
				else if(space_timer> 0)begin
					space_timer <= space_timer - 1;
				end
				
				//if at start reset score
				if(game_state == START)begin
					score <= 0;
				end
				else if(game_state == PLAY) begin
					if((tube_x_prev + 80 >= 100) && (tube_x + 80 < 100)) begin// if the tubes pass the flappy then add point
						if(score < 99) //max out the score at 99
							score <= score + 1;
					end
				end
            //update high score if needed
            else if (game_state == GAMEOVER) begin
                if(score > high_score) // assign new high score if current game beat high
                    high_score <= score;
            end
       end
    end


//------tubes -----
parameter TUBE_WIDTH = 80;
parameter TUBE_GAP = 120;
parameter TUBE_HEIGHT = 300;

wire [10:0] tube_x; //the most left side of the tube
reg [9:0] tube_x_prev;
wire [8:0] gap_y; // the center of the gapp

tube u_tube (resetn, CLOCK_50, in_play, tube_x, gap_y);

wire[8:0] gap_top = gap_y - (TUBE_GAP /2);
wire [8:0] gap_bottom = gap_y + (TUBE_GAP/2);
//finding if pixel is within tube area
wire tube_x_overlap = (X < tube_x) && (X + TUBE_WIDTH >= tube_x);
wire top_tube_overlap = tube_x_overlap && (Y < gap_top);
wire bottom_tube_overlap = tube_x_overlap && (Y>= gap_bottom);

wire [14:0] top_tube_address = ((gap_top - Y - 1) * TUBE_WIDTH) + (X + TUBE_WIDTH - tube_x);
wire [14:0] bottom_tube_address = ((Y - gap_bottom) * TUBE_WIDTH) + (X + TUBE_WIDTH - tube_x);

wire [8:0] top_tube_pixel, bottom_tube_pixel,tube_pixel;
reg [14:0] tube_address;
//So we use less RAM by only using one memory for both top and bottom tube
//and chose which address to use based on which tube we are on in region
always@(*)
begin
	if(top_tube_overlap)
		tube_address = top_tube_address;
	else
		tube_address = bottom_tube_address;
end

bottom_tube_mem u_tube_mem (.address(tube_address), .clock(clock_25), .q(tube_pixel));

//------------
//-------------------FLAPPY BIRD STUFF
   
	parameter FLAPPY_HEIGHT = 48;
	parameter FLAPPY_WIDTH = 48;
	wire [9:0] flappy_x;
	wire [8:0] flappy_y;
	wire in_play = (game_state == PLAY);
    
	flappy u_flappy(resetn, CLOCK_50, flap_up, flap_down, in_play, flappy_x, flappy_y);
		defparam u_flappy.flappy_height = FLAPPY_HEIGHT;
 
    
	wire[11:0] flappy_address = ((Y-flappy_y) * FLAPPY_WIDTH) + (X - flappy_x + 1);
    wire[8:0] flappy_pixel;
	 
    flappy_48_mem u_flappy_mem (.address(flappy_address),.clock(clock_25), .q(flappy_pixel));
    wire flappy_overlap = (X >= flappy_x) && (X < (flappy_x + FLAPPY_WIDTH)) && 
                          (Y >= flappy_y) && (Y < (flappy_y + FLAPPY_HEIGHT));
	
	
//------------------------------------------
   
//------------------------------------------
    parameter START_WIDTH =256;
	 parameter START_HEIGHT =64;
	 parameter start_x = (SCREEN_WIDTH - START_WIDTH) /2;
	 parameter start_y = (SCREEN_HEIGHT - START_HEIGHT) /2;
	 wire [8:0] start_pixel;
	 wire [9:0]start_x_mem = X - start_x;
	 wire [8:0] start_y_mem = Y - start_y;
	 start_mem u_start_mem ({start_y_mem[5:0], start_x_mem[7:0]}, clock_25, start_pixel);
	 wire start_overlap = (X >= start_x) && (X < (start_x + START_WIDTH)) && (Y >= start_y) && (Y < (start_y + START_HEIGHT)) ;
	 //------------------------------------------
    parameter GAMEOVER_WIDTH =256;
	 parameter GAMEOVER_HEIGHT =32;
	 parameter gameover_x = (SCREEN_WIDTH - GAMEOVER_WIDTH) /2;
	 parameter gameover_y = (SCREEN_HEIGHT - GAMEOVER_HEIGHT) /2;
	 wire [8:0] gameover_pixel;

	 wire [12:0] gameover_address = ((Y - gameover_y) * GAMEOVER_WIDTH) + (X - gameover_x +1);
	 gameover_mem u_gameover_mem (gameover_address, clock_25, gameover_pixel);
	 wire gameover_overlap = (X >= gameover_x) && (X < (gameover_x + GAMEOVER_WIDTH)) && (Y >= gameover_y) && (Y < (gameover_y + GAMEOVER_HEIGHT)) ;
// ------------------BACKGROUND PIXELS -----------------
	wire [18:0] bg_address = (Y * SCREEN_WIDTH) + X;    
 
	wire [8:0] bg_pixel; 
	play_mem u_play (.address(bg_address), .clock(clock_25),.q(bg_pixel));
// --------------------------------------------


//-----COLLISION----
    wire flappy_right = flappy_x + FLAPPY_WIDTH;
    wire flappy_bottom = flappy_y + FLAPPY_HEIGHT;
    wire tube_right = tube_x + TUBE_WIDTH;

    wire x_collision = (flappy_right > tube_x) && (flappy_x < tube_right);

    wire top_tube_collision = flappy_y < gap_top;
    wire bottom_tube_collision = flappy_bottom > gap_bottom;


    wire collision_detected = (in_play && x_collision && (top_tube_collision || bottom_tube_collision ) ) ||(flappy_overlap && (bottom_tube_overlap || top_tube_overlap));

//----------------------------------

//-------------DISPLAY STUFFF---
	rollingScoreDisplay u_roll(

    .clk(CLOCK_50)
    ,.resetn(resetn),   
    .enable(!in_play),      // only display during GAME OVER
	.score(score),
	.high_score(high_score),
    .HEX5(HEX5),
    .HEX4(HEX4),
    .HEX3(HEX3),
   .HEX2(HEX2),
    .HEX1(HEX1),
    .HEX0(HEX0)
	);
	

	//-------------VGA STUFF
    wire clock_25;
    wire on_screen;
 
    vga_controller u_vga (
        .vga_clock(CLOCK_50),
        .resetn(resetn), 
        .VGA_HS(VGA_HS), 
        .VGA_VS(VGA_VS), 
        .VGA_BLANK_N(VGA_BLANK_N),
        .VGA_SYNC_N(VGA_SYNC_N), 
        .VGA_CLK(VGA_CLK) ,       
        .XC(XC),                   
        .YC(YC),                   
        .on_screen(on_screen), 
        .clock_25_out(clock_25));
//-----VGAAAAAAAAAA */

//--------------DECIDING WHAT FINAL PIXEL IS AND OUTPUTTING it
    reg [8:0] final_pixel;
    // Green = transparent
		parameter TRANSPARENT_COLOR =9'b000_111_000;

    always@(*)
    begin
		if(start_overlap && game_state == START && start_pixel != TRANSPARENT_COLOR)
			final_pixel = start_pixel;
		else if(flappy_overlap && game_state == PLAY && flappy_pixel != TRANSPARENT_COLOR)
			final_pixel = flappy_pixel;
		else if((top_tube_overlap||bottom_tube_overlap) && game_state == PLAY &&  tube_pixel != TRANSPARENT_COLOR)
			final_pixel = tube_pixel;
		else if(gameover_overlap && game_state == GAMEOVER &&  gameover_pixel !=9'b000_000_000) //used black as background here
			final_pixel = gameover_pixel;
		else
			final_pixel = bg_pixel;
    end

	output_RGB u_RGB (final_pixel, on_screen, VGA_R, VGA_G, VGA_B);


//-----------------   
     
endmodule

