// Passes simulated voltage and current measurements to the energy monitor.
module sensor_input_adapter (
    // Voltage measurement in millivolts.
    input  wire [17:0] voltage_in_mV,
    // Current measurement in milliamps.
    input  wire [15:0] current_in_mA,
    // Voltage output in millivolts.
    output wire [17:0] voltage_mV,
    // Current output in milliamps.
    output wire [15:0] current_mA
);

    assign voltage_mV = voltage_in_mV;
    assign current_mA = current_in_mA;

endmodule
