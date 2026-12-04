`timescale 1ns/1ps

module tb_sensor_input_adapter;

    reg  [17:0] voltage_in_mV;
    reg  [15:0] current_in_mA;
    wire [17:0] voltage_mV;
    wire [15:0] current_mA;
    integer fail_count;

    sensor_input_adapter dut (
        .voltage_in_mV(voltage_in_mV),
        .current_in_mA(current_in_mA),
        .voltage_mV(voltage_mV),
        .current_mA(current_mA)
    );

    task run_test;
        input [17:0] test_voltage_mV;
        input [15:0] test_current_mA;
        input integer test_number;
        begin
            voltage_in_mV = test_voltage_mV;
            current_in_mA = test_current_mA;
            #1;

            if ((voltage_mV === test_voltage_mV) &&
                (current_mA === test_current_mA)) begin
                $display(
                    "PASS: Test %0d - voltage=%0d mV, current=%0d mA",
                    test_number, voltage_mV, current_mA
                );
            end else begin
                fail_count = fail_count + 1;
                $display(
                    "FAIL: Test %0d - expected voltage=%0d mV, current=%0d mA; got voltage=%0d mV, current=%0d mA",
                    test_number, test_voltage_mV, test_current_mA,
                    voltage_mV, current_mA
                );
            end
        end
    endtask

    initial begin
        fail_count = 0;

        run_test(18'd0,       16'd0,       1);
        run_test(18'd230000,  16'd1000,    2);
        run_test(18'd120000,  16'd750,     3);
        run_test(18'h3ffff,   16'hffff,    4);
        run_test(18'h3ffff,   16'd0,       5);
        run_test(18'd0,       16'hffff,    6);
        run_test(18'd1,       16'd1,       7);

        if (fail_count == 0)
            $display("PASS: All 7 test cases passed.");
        else
            $display("FAIL: %0d of 7 test cases failed.", fail_count);

        $finish;
    end

endmodule
