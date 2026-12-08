
`timescale 1ns/1ps

module tb_load_controller;

reg clk;
reg reset;
reg automatic_mode;

reg [2:0] priority_loads;
reg [2:0] manual_loads;

wire [2:0] load_status;
wire [2:0] relay_control;
wire [1:0] fsm_state;

integer errors;

load_controller #(
    .CONTROL_INTERVAL_CYCLES(4)
) dut (

    .clk(clk),
    .reset(reset),
    .automatic_mode(automatic_mode),

    .priority_loads(priority_loads),
    .manual_loads(manual_loads),

    .load_status(load_status),
    .relay_control(relay_control),
    .fsm_state(fsm_state)
);

// Clock generation
initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

// Test task
task check_status;
    input [2:0] expected;
    input [200*8:1] test_name;

    integer timeout_count;

    begin
        timeout_count = 0;

        while ((load_status !== expected) &&
               (timeout_count < 100)) begin

            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;

        end

        if (load_status === expected) begin
            $display("PASS: %0s; load_status=%b",
                     test_name, load_status);
        end

        else begin
            $display("FAIL: %0s; expected=%b actual=%b",
                     test_name, expected, load_status);

            errors = errors + 1;
        end
    end
endtask

// Main test sequence
initial begin

    errors = 0;

    reset = 1'b1;
    automatic_mode = 1'b1;

    priority_loads = 3'b111;
    manual_loads = 3'b000;

    $monitor(
        "Time=%0t Auto=%b Priority=%b Manual=%b Status=%b State=%b",
        $time,
        automatic_mode,
        priority_loads,
        manual_loads,
        load_status,
        fsm_state
    );

    // Reset test
    #12;

    if (load_status !== 3'b100) begin
        $display("FAIL: Reset state");
        errors = errors + 1;
    end

    else begin
        $display("PASS: Reset state");
    end

    reset = 1'b0;

    // Test 1: Automatic mode - all loads ON
    @(negedge clk);
    priority_loads = 3'b111;

    check_status(3'b111, "All loads ON");

    // Test 2: Essential load OFF
    @(negedge clk);
    priority_loads = 3'b101;

    check_status(3'b101, "Essential load OFF");

    // Test 3: Critical load only
    @(negedge clk);
    priority_loads = 3'b100;

    check_status(3'b100, "Critical load only");

    // Test 4: Restore all loads
    @(negedge clk);
    priority_loads = 3'b111;

    check_status(3'b111, "Restore all loads");

    // Test 5: Manual mode
    @(negedge clk);
    automatic_mode = 1'b0;
    manual_loads = 3'b001;

    check_status(3'b101, "Manual mode");

    // Test 6: Change manual load request
    @(negedge clk);
    manual_loads = 3'b010;

    check_status(3'b110, "Manual load change");

    // Test 7: Reset during operation
    @(negedge clk);
    reset = 1'b1;

    #1;

    if (load_status !== 3'b100) begin
        $display("FAIL: Reset during operation");
        errors = errors + 1;
    end

    else begin
        $display("PASS: Reset during operation");
    end

    #10;

    if (errors == 0)
        $display("ALL TESTS PASSED");

    else
        $display("TESTS FINISHED WITH %0d ERRORS", errors);

    $finish;

end

endmodule
