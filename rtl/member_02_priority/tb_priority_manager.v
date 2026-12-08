
module tb_priority_manager;

    reg [2:0] load_request;
    reg [15:0] available_power;

    reg [15:0] critical_power;
    reg [15:0] essential_power;
    reg [15:0] nonessential_power;

    wire [2:0] load_enable_request;

    priority_manager uut (
        .load_request(load_request),
        .available_power(available_power),
        .critical_power(critical_power),
        .essential_power(essential_power),
        .nonessential_power(nonessential_power),
        .load_enable_request(load_enable_request)
    );

    initial begin

        $display("Priority Manager Test");

        $monitor(
            "Available=%d W | Requests=%b | Enabled=%b",
            available_power,
            load_request,
            load_enable_request
        );

        // Test 1: All loads ON, 70W available
        load_request = 3'b111;
        available_power = 70;
        critical_power = 10;
        essential_power = 50;
        nonessential_power = 20;
        #10;

        // Test 2: All loads ON, 80W available
        available_power = 80;
        #10;

        // Test 3: Only critical load requested
        load_request = 3'b100;
        available_power = 70;
        #10;

        // Test 4: Only 5W available
        available_power = 5;
        #10;

        // Test 5: No loads requested
        load_request = 3'b000;
        available_power = 100;
        #10;

        $display("Priority Manager Test Completed");

        $finish;

    end

endmodule
