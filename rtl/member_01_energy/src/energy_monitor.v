// Integrates voltage/current adaptation, power calculation, and energy accumulation.
module energy_monitor (
    input  wire        clk,
    input  wire        reset,
    input  wire        sample_enable,
    input  wire [17:0] voltage_in_mV,
    input  wire [15:0] current_in_mA,
    output wire [17:0] voltage_mV,
    output wire [15:0] current_mA,
    output wire [24:0] power_mW,
    output wire [63:0] energy_mJ
);

    // Adapt the digital voltage and current inputs for the monitoring path.
    sensor_input_adapter sensor_input_adapter_inst (
        .voltage_in_mV(voltage_in_mV),
        .current_in_mA(current_in_mA),
        .voltage_mV(voltage_mV),
        .current_mA(current_mA)
    );

    // Calculate power from the adapted voltage and current values.
    power_calculator power_calculator_inst (
        .voltage_mV(voltage_mV),
        .current_mA(current_mA),
        .power_mW(power_mW)
    );

    // Accumulate calculated power when the external sample pulse is enabled.
    energy_accumulator energy_accumulator_inst (
        .clk(clk),
        .reset(reset),
        .sample_enable(sample_enable),
        .power_mW(power_mW),
        .energy_mJ(energy_mJ)
    );

endmodule
