`timescale 1ns/1ps

module tb_power_calculator;

    reg  [17:0] voltage_mV;
    reg  [15:0] current_mA;
    wire [24:0] power_mW;
    integer passed_count;
    integer failed_count;

    power_calculator dut (
        .voltage_mV(voltage_mV),
        .current_mA(current_mA),
        .power_mW(power_mW)
    );

    task run_test;
        input [17:0] test_voltage_mV;
        input [15:0] test_current_mA;
        input [24:0] expected_power_mW;
        input integer test_number;
        begin
            voltage_mV = test_voltage_mV;
            current_mA = test_current_mA;
            #10;

            if (power_mW === expected_power_mW) begin
                passed_count = passed_count + 1;
                $display(
                    "PASS: Test %0d - %0d mV x %0d mA = %0d mW",
                    test_number, test_voltage_mV, test_current_mA, power_mW
                );
            end else begin
                failed_count = failed_count + 1;
                $display(
                    "FAIL: Test %0d - %0d mV x %0d mA: expected %0d mW, got %0d mW",
                    test_number, test_voltage_mV, test_current_mA,
                    expected_power_mW, power_mW
                );
            end
        end
    endtask

    initial begin
        passed_count = 0;
        failed_count = 0;

        run_test(18'd230000, 16'd1000, 25'd230000,   1);
        run_test(18'd120000, 16'd750,  25'd90000,    2);
        run_test(18'd1000,   16'd1000, 25'd1000,     3);
        run_test(18'd0,      16'd1000, 25'd0,        4);
        run_test(18'd230000, 16'd0,    25'd0,        5);
        run_test(18'd1,      16'd1,    25'd0,        6);
        run_test(18'd262143, 16'd65535,25'd17179541, 7);

        $display(
            "TOTAL: %0d passed, %0d failed",
            passed_count, failed_count
        );
        $finish;
    end

endmodule
