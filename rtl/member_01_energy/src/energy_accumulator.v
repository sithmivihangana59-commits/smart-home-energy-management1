// Accumulates sampled power as energy in millijoules.
module energy_accumulator (
    input  wire        clk,
    input  wire        reset,
    input  wire        sample_enable,
    input  wire [24:0] power_mW,
    output reg  [63:0] energy_mJ
);

    // Each sample_enable pulse represents one second; mW * 1 second = mJ.
    // power_mW is zero-extended before it is added to the 64-bit accumulator.
    wire [63:0] power_mW_extended;
    wire [64:0] energy_sum;

    assign power_mW_extended = {39'b0, power_mW};
    assign energy_sum = {1'b0, energy_mJ} + {1'b0, power_mW_extended};

    always @(posedge clk) begin
        // Synchronous reset has priority over sample_enable.
        if (reset) begin
            energy_mJ <= 64'd0;
        end else if (sample_enable) begin
            // The 65th sum bit indicates overflow; saturate instead of wrapping.
            if (energy_sum[64])
                energy_mJ <= 64'hFFFF_FFFF_FFFF_FFFF;
            else
                energy_mJ <= energy_sum[63:0];
        end
        // With sample_enable low, retain the previous accumulated energy.
    end

endmodule
