
module tb_overload_detector;

    reg [31:0] total_demand;
    reg [15:0] available_power;

    wire overload;

    overload_detector uut (
        .total_demand(total_demand),
        .available_power(available_power),
        .overload(overload)
    );

    initial begin

        $display("Overload Detector Test");

        $monitor("Demand=%d W | Available=%d W | Overload=%b",
                 total_demand, available_power, overload);

        // Test 1: Overload
        total_demand = 80;
        available_power = 70;
        #10;

        // Test 2: No overload
        total_demand = 60;
        available_power = 70;
        #10;

        // Test 3: Equal power
        total_demand = 70;
        available_power = 70;
        #10;

        // Test 4: High overload
        total_demand = 100;
        available_power = 50;
        #10;

        $display("Test Completed");

        $finish;

    end

endmodule
