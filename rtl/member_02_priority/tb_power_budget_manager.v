
module tb_power_budget_manager;

    reg [2:0] load_request;
    reg [15:0] available_power;

    reg [15:0] critical_power;
    reg [15:0] essential_power;
    reg [15:0] nonessential_power;

    wire [31:0] total_demand;
    wire overload;

    power_budget_manager uut (
        .load_request(load_request),
        .available_power(available_power),
        .critical_power(critical_power),
        .essential_power(essential_power),
        .nonessential_power(nonessential_power),
        .total_demand(total_demand),
        .overload(overload)
    );

    initial begin

        $display("Power Budget Manager Test");

        $monitor("Request=%b Available=%d Demand=%d Overload=%b",
                 load_request,
                 available_power,
                 total_demand,
                 overload);

        // Test 1: All loads ON, available power 70W
        load_request = 3'b111;
        available_power = 70;
        critical_power = 10;
        essential_power = 50;
        nonessential_power = 20;
        #10;

        // Test 2: All loads ON, available power 80W
        available_power = 80;
        #10;

        // Test 3: Only critical load ON
        load_request = 3'b100;
        available_power = 70;
        #10;

        // Test 4: Critical and essential ON
        load_request = 3'b110;
        available_power = 50;
        #10;

        $display("All tests completed");

        $finish;

    end

endmodule
