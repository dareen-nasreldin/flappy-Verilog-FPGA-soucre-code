module rollingScoreDisplay(
	input wire clk,         // CLOCK_50
	input wire resetn,      // active-low reset
	input wire enable,      // only display during GAME OVER

	input  wire [6:0] score,
	input  wire [6:0] high_score,
	output reg [6:0] HEX5,
	output reg [6:0] HEX4,
	output reg [6:0] HEX3,
	output reg [6:0] HEX2,
	output reg [6:0] HEX1,
	output reg [6:0] HEX0);
	 
	 
	wire [6:0] high_digit1;
   wire [6:0] high_digit0;

	wire [6:0] digit1;
	wire [6:0] digit0;

	parameter BLANK = 7'b1111111;
	parameter H     = 7'b0001001;
	parameter U     = 7'b1000001;

	score_to_7seg u_high (high_score, high_digit1, high_digit0);
	score_to_7seg u_score (score, digit1, digit0);
    //-------------------------------------------------------
    // DIVIDER + POSITION LOGIC (same as Lab 4)
    //-------------------------------------------------------
    reg [25:0] large_counter;     // 1 second counter
    reg [3:0] cycle;

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            large_counter  <= 0;
            cycle <= 0;
        end
        else if (!enable) begin
            // whenever display is disabled, reset scroll
            large_counter  <= 0;
            cycle <= 0;
        end
        else begin
            if (large_counter == 26'd25_000_000) begin
                large_counter <= 0;
                // move to next frame
                if (cycle == 8)
                    cycle <= 0;
                else
                    cycle <= cycle + 1;
            end else begin
                large_counter <= large_counter + 1;
            end
        end
    end

    //-------------------------------------------------------
    // DISPLAY FRAME LOGIC (6 scrolling frames)
    //-------------------------------------------------------
    always @(*) begin
        if (!enable) begin
            HEX5 = BLANK;
            HEX4 = BLANK;
            HEX3 = BLANK;
            HEX2 = BLANK;
            HEX1 = digit1;
            HEX0 = digit0;
        end else begin
            case(cycle)
                //-----------------------------------------------------------
                // FRAME 0: H hiT hiO  U cuT cuO
                //-----------------------------------------------------------
                4'd0: begin
                    HEX5 = H;
                    HEX4 = high_digit1;
                    HEX3 = high_digit0;
                    HEX2 = BLANK;
                    HEX1 = U;
                    HEX0 = digit1;
                end

                //-----------------------------------------------------------
                // FRAME 1: _ H hiT hiO  U cuT
                //-----------------------------------------------------------
                4'd1: begin
                    HEX5 = BLANK;
                    HEX4 = H;
                    HEX3 = high_digit1;
                    HEX2 = high_digit0;
                    HEX1 = BLANK;
                    HEX0 = U;
                end

                //-----------------------------------------------------------
                // FRAME 2: _ _ H hiT hiO  U
                //-----------------------------------------------------------
                4'd2: begin
                    HEX5 = BLANK;
                    HEX4 = BLANK;
                    HEX3 = H;
                    HEX2 = high_digit1;
                    HEX1 = high_digit0;
                    HEX0 = BLANK;
                end

                //-----------------------------------------------------------
                // FRAME 3: _ _ _ H hiT hiO
                //-----------------------------------------------------------
                4'd3: begin
                    HEX5 = digit0;
                    HEX4 = BLANK;
                    HEX3 = BLANK;
                    HEX2 = H;
                    HEX1 = high_digit1;
                    HEX0 = high_digit0;
                end

                //-----------------------------------------------------------
                // FRAME 4: _ _ _ _ H hiT
                //-----------------------------------------------------------
                4'd4: begin
                    HEX5 = digit1;
                    HEX4 = digit0;
                    HEX3 = BLANK;
                    HEX2 = BLANK;
                    HEX1 = H;
                    HEX0 = high_digit1;
                end

                //-----------------------------------------------------------
                // FRAME 5: _ _ _ _ _ H
                //-----------------------------------------------------------
                4'd5: begin
                    HEX5 = U;
                    HEX4 = digit1;
                    HEX3 = digit0;
                    HEX2 = BLANK;
                    HEX1 = BLANK;
                    HEX0 = H;
                end
                4'd6: begin
                    HEX5 = BLANK;
                    HEX4 = U;
                    HEX3 = digit1;
                    HEX2 = digit0;
                    HEX1 = BLANK;
                    HEX0 = BLANK;
                end
                4'd7: begin
                    HEX5 = high_digit0;
                    HEX4 = BLANK;
                    HEX3 = U;
                    HEX2 = digit1;
                    HEX1 = digit0;
                    HEX0 = BLANK;
                end
                4'd8: begin
                    HEX5 = high_digit1;
                    HEX4 = high_digit0;
                    HEX3 = BLANK;
                    HEX2 = U;
                    HEX1 = digit1;
                    HEX0 = digit0;
                end
                default: begin
                    HEX5 = BLANK;
                    HEX4 = BLANK;
                    HEX3 = BLANK;
                    HEX2 = BLANK;
                    HEX1 = BLANK;
                    HEX0 = BLANK;
                end
            endcase
        end
    end

endmodule
