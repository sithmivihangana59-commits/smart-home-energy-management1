`timescale 1ns/1ps
// Nexys A7 seven-segment driver. seg_n order is {dp,g,f,e,d,c,b,a};
// digit_en_n[7] selects the leftmost digit. All display outputs are active-low.
module seven_segment_driver #(
    parameter integer CLK_HZ = 100000000,
    parameter integer REFRESH_HZ = 1000
)(
    input wire clk, input wire reset,
    input wire [31:0] digits, // eight packed hexadecimal nibbles, digit 7 at [31:28]
    input wire [7:0] decimal_points, // active-high request, bit 7 is leftmost
    output reg [7:0] seg_n,
    output reg [7:0] digit_en_n
);
    localparam integer DIVISOR = (CLK_HZ / (REFRESH_HZ * 8)) < 1 ? 1 : (CLK_HZ / (REFRESH_HZ * 8));
    localparam integer CW = $clog2(DIVISOR + 1);
    reg [CW-1:0] divider;
    reg [2:0] scan;
    reg [3:0] nibble;
    reg [6:0] pattern;
    always @(posedge clk) begin
        if (reset) begin divider <= 0; scan <= 0; end
        else if (divider == DIVISOR-1) begin divider <= 0; scan <= scan + 1'b1; end
        else divider <= divider + 1'b1;
    end
    always @* begin
        nibble = digits[scan*4 +: 4];
        case (nibble)
            4'h0: pattern=7'b1000000; 4'h1: pattern=7'b1111001;
            4'h2: pattern=7'b0100100; 4'h3: pattern=7'b0110000;
            4'h4: pattern=7'b0011001; 4'h5: pattern=7'b0010010;
            4'h6: pattern=7'b0000010; 4'h7: pattern=7'b1111000;
            4'h8: pattern=7'b0000000; 4'h9: pattern=7'b0010000;
            4'hA: pattern=7'b0001000; 4'hB: pattern=7'b0000011;
            4'hC: pattern=7'b1000110; 4'hD: pattern=7'b0100001;
            4'hE: pattern=7'b0000110; default: pattern=7'b0001110;
        endcase
        if (reset) begin
            digit_en_n = 8'hFF;
            seg_n = 8'hFF;
        end else begin
            digit_en_n = ~(8'b00000001 << scan);
            seg_n = {~decimal_points[scan], pattern};
        end
    end
endmodule
