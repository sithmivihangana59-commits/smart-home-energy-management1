`timescale 1ns/1ps
// Displays unsigned decimal quantities in fixed units. Inputs are mV, mA, mW,
// and whole Wh; decimal points render V, A, W with three fractional places.
// Eight digits show 0..99,999,999; overflow is asserted above that limit.
module display_controller(
    input wire [1:0] selection, // 0 voltage, 1 current, 2 power, 3 energy
    input wire [31:0] voltage_mV, current_mA, power_mW,
    input wire [63:0] energy_Wh,
    output reg [31:0] digits,
    output reg [7:0] decimal_points,
    output reg overflow
);
    reg [63:0] value;
    integer i;
    reg [63:0] work;
    always @* begin
        case (selection)
            2'd0: value=voltage_mV; 2'd1: value=current_mA;
            2'd2: value=power_mW; default: value=energy_Wh;
        endcase
        work=value; digits=0;
        for (i=0; i<8; i=i+1) begin
            digits[i*4 +: 4] = work % 64'd10;
            work = work / 64'd10;
        end
        overflow = (work != 0);
        decimal_points=0;
        if (selection != 2'd3) decimal_points[3]=1'b1; // xxx.xxx units
    end
endmodule
