module bcd_to_7seg (
    input  wire [3:0] bcd_in,       // 4-bit BCD (0-9)
    output reg  [6:0] segments_out  
);

    parameter BLANK = 7'b1111111;
    parameter ZERO  = 7'b1000000;
    parameter ONE   = 7'b1111001;
    parameter TWO   = 7'b0100100;
    parameter THREE = 7'b0110000;
    parameter FOUR  = 7'b0011001;
    parameter FIVE  = 7'b0010010;
    parameter SIX   = 7'b0000010;
    parameter SEVEN = 7'b1111000;
    parameter EIGHT = 7'b0000000;
    parameter NINE  = 7'b0010000;

    always @(*) begin
        case (bcd_in)
            4'd0:    segments_out = ZERO;
            4'd1:    segments_out = ONE;
            4'd2:    segments_out = TWO;
            4'd3:    segments_out = THREE;
            4'd4:    segments_out = FOUR;
            4'd5:    segments_out = FIVE;
            4'd6:    segments_out = SIX;
            4'd7:    segments_out = SEVEN;
            4'd8:    segments_out = EIGHT;
            4'd9:    segments_out = NINE;
            default: segments_out = BLANK;
        endcase
    end

endmodule