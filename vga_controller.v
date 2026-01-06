

module vga_controller(vga_clock, resetn,
        VGA_HS, VGA_VS, VGA_BLANK_N,
        VGA_SYNC_N, VGA_CLK , XC, YC, on_screen,
        clock_25_out // Output the 25MHz clock
        );
    
    // The VGA resolution
    parameter RESOLUTION = "640x480";
    parameter COLOR_DEPTH = 9;
    parameter nX = 10, nY = 9, Mn = 19;
    parameter COLS = 640, ROWS = 480;
    
    // Timing parameters:
    parameter C_VERT_NUM_PIXELS  = 11'd480;
    parameter C_VERT_SYNC_START  = 11'd493;
    parameter C_VERT_SYNC_END    = 11'd494; 
    parameter C_VERT_TOTAL_COUNT = 11'd525;

    parameter C_HORZ_NUM_PIXELS  = 11'd640;
    parameter C_HORZ_SYNC_START  = 11'd659;
    parameter C_HORZ_SYNC_END    = 11'd754; 
    parameter C_HORZ_TOTAL_COUNT = 11'd800; 
        
    /*****************************************************************************/
    /* Declare inputs and outputs.                                               */
    /*****************************************************************************/ 
    input wire vga_clock, resetn; // 50MHz clock
    output reg VGA_HS;
    output reg VGA_VS;
    output reg VGA_BLANK_N;
    output wire VGA_SYNC_N;
    output wire VGA_CLK; 
    output reg [9:0] XC; 
    output reg [8:0] YC;
    output on_screen;
    output wire clock_25_out; // Output the 25MHz clock
    
    /*****************************************************************************/
    /* Local Signals.                                                            */
    /*****************************************************************************/
    
 reg VGA_HS_reg;
    reg VGA_VS_reg;
    reg vga_drawing_reg; 
    reg [9:0] xCounter, yCounter;
    reg xCounter_clear;
    wire yCounter_clear;
    wire vcc;
    
     wire clock_25;
    assign vcc =1'b1;
     vga_pll mypll(
         vga_clock, // 50MHz in
         clock_25    // 25MHz out
     );
     
     assign clock_25_out = clock_25;
     assign VGA_CLK = clock_25; // Output 25MHz clock
     
    // Horizontal Counter (25MHz)
 always @(posedge clock_25 or negedge resetn)
    begin
        if (!resetn) begin
            xCounter <= 10'd0;
            xCounter_clear <= 1'b0;
        end
        else if (xCounter == (C_HORZ_TOTAL_COUNT-1)) begin
            xCounter <= 10'd0;
            xCounter_clear <= 1'b1;
        end
        else begin
            xCounter <= xCounter + 1'b1;
            xCounter_clear <= 1'b0;
        end
    end

    // Vertical Counter (25MHz)
 always @(posedge clock_25 or negedge resetn)
    begin
        if (!resetn)
            yCounter <= 10'd0;
        else if (xCounter_clear && yCounter_clear)
            yCounter <= 10'd0;
        else if (xCounter_clear)
            yCounter <= yCounter + 1'b1;
    end
    assign yCounter_clear = (yCounter == (C_VERT_TOTAL_COUNT-1)); 
    
    // Sync and Blanking Logic (25MHz)
always @(posedge clock_25)
    begin
        // Generate raw signals
        VGA_HS_reg <= ~((xCounter >= C_HORZ_SYNC_START) && (xCounter <= C_HORZ_SYNC_END));
        VGA_VS_reg <= ~((yCounter >= C_VERT_SYNC_START) && (yCounter <= C_VERT_SYNC_END));
        vga_drawing_reg <= ((xCounter < C_HORZ_NUM_PIXELS) && (yCounter < C_VERT_NUM_PIXELS)); 
    
        // Output 1-cycle-delayed signals
        VGA_HS <= VGA_HS_reg;
        VGA_VS <= VGA_VS_reg;
        VGA_BLANK_N <= vga_drawing_reg; // This is the main "on-screen" signal
    end
    
    // XC, YC, and vga_drawing output generation (25MHz)
    // This provides the raw coordinates to the 50MHz pipeline
always @(posedge clock_25 or negedge resetn)
    begin
        if(!resetn)
        begin
            XC <= 0;
            YC <= 0;
        end
        else
        begin
            if (on_screen) // Use the 1-cycle-delayed signal
            begin
                XC <= xCounter;
                YC <= yCounter;
            end 
            else 
            begin
                XC <= 0;
                YC <= 0;
            end
        end
    end
    
    assign VGA_SYNC_N = vcc;
	 
	wire on_screen;
	
	assign on_screen = (({1'b0, xCounter} >= 0) & ({1'b0, xCounter} < C_HORZ_NUM_PIXELS+2) &
                       ({1'b0, yCounter} < C_VERT_NUM_PIXELS));
    
endmodule
