
module overload_detector (

    input wire [31:0] total_demand,
    input wire [15:0] available_power,

    output wire overload

);

    // Check whether power demand exceeds available power

    assign overload =
        total_demand > {16'b0, available_power};

endmodule
