module randomNum #(parameter INITIAL_SEED = 16'h14)(
	input wire reset_n,
 	input wire clk,
	output reg [7:0] random_val
);
	reg [15:0] seed;
	wire next_bit;
	//use XOR to shift bits down in the register
        //next bit is inserted at the right most posistion
	assign next_bit = (seed[15] ^ seed[13] ^ seed[12] ^ seed[10]);
	initial seed = INITIAL_SEED;
	//create a register
	//whenever psotive edge occurs do the follwing
	always @(posedge clk) begin
		//multiplexer
		//active low reset
		if (!reset_n) begin
			//assign seed to something
			seed <= INITIAL_SEED; 

		end else begin
			//shift all the bits be one
			seed <= {seed[14:0], next_bit};
	end


	end
	wire [3:0] rand_range = seed[3:0]; //to get range 0-15
    always @(*) begin
		case (rand_range)
			4'd0:  random_val = 8'd0;
			4'd1:  random_val = 8'd20;
			4'd2:  random_val = 8'd40;
			4'd3:  random_val = 8'd60;
            4'd4:  random_val = 8'd80;
            4'd5:  random_val = 8'd100;
            4'd6:  random_val = 8'd120;
            4'd7:  random_val = 8'd140;
            4'd8:  random_val = 8'd160;
            4'd9:  random_val = 8'd180;
            4'd10: random_val = 8'd200;
            4'd11: random_val = 8'd220;
            4'd12: random_val = 8'd240;
            4'd13: random_val = 8'd35;
            4'd14: random_val = 8'd185;
            4'd15: random_val = 8'd95;   
        endcase
    end


endmodule
