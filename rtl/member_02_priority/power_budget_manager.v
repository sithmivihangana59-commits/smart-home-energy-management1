
module power_budget_manager (

    input wire [2:0] load_request,

    input wire [15:0] available_power,

    input wire [15:0] critical_power,
    input wire [15:0] essential_power,
    input wire [15:0] nonessential_power,

    output wire [31:0] total_demand,
    output wire overload

);

    // Calculate power demand of each requested load

    wire [31:0] critical_demand;
    wire [31:0] essential_demand;
    wire [31:0] nonessential_demand;

    assign critical_demand =
        load_request[2] ? critical_power : 32'd0;

    assign essential_demand =
        load_request[1] ? essential_power : 32'd0;

    assign nonessential_demand =
        load_request[0] ? nonessential_power : 32'd0;

    // Calculate total power demand

    assign total_demand =
        critical_demand +
        essential_demand +
        nonessential_demand;

    // Detect overload condition

overload_detector detector_inst (
    .total_demand(total_demand),
    .available_power(available_power),
    .overload(overload)
);

endmodule
