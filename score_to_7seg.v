module score_to_7seg (
    input  wire [3:0] score_in,       // 7-bit score (0-99)
    output [6:0] digit1_segments, // 7-seg for tens digit
    output [6:0] digit0_segments // 7-seg for units digit
);

    wire [6:0] digit1;
    wire [6:0] digit0;
//ex: 89
    assign digit1 = score_in / 10; //= 8
    assign digit0  = score_in % 10;//= 9

    // Instantiate bcd_to_7seg for tens digit
    bcd_to_7seg bcd_to_7seg_digit1 (
        .bcd_in(digit1),
        .segments_out(digit1_segments)//used to drive the HEX1
    );

    // Instantiate bcd_to_7seg for units digit
    bcd_to_7seg bcd_to_7seg_digit0 ( //used to drive the HEX0
        .bcd_in(digit0),
        .segments_out(digit0_segments)
    );
endmodule