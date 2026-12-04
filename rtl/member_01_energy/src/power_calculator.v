// Calculates integer power in milliwatts from voltage and current inputs.
module power_calculator (
    input  wire [17:0] voltage_mV,
    input  wire [15:0] current_mA,
    output wire [24:0] power_mW
);

    // Zero-extend both unsigned inputs so the product has an explicit 34-bit width.
    wire [33:0] voltage_extended;
    wire [33:0] current_extended;
    wire [33:0] power_product_uW;
    wire [33:0] power_mW_full;

    assign voltage_extended = {16'b0, voltage_mV};
    assign current_extended = {18'b0, current_mA};

    // mV multiplied by mA yields microwatts; divide by 1000 for integer milliwatts.
    assign power_product_uW = voltage_extended * current_extended;
    assign power_mW_full = power_product_uW / 34'd1000;

    // The maximum quotient fits in 25 bits for the specified input widths.
    assign power_mW = power_mW_full[24:0];

endmodule
