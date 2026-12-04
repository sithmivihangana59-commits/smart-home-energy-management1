`timescale 1ns/1ps

module tb_energy_monitor;

    reg         clk;
    reg         reset;
    reg         sample_enable;
    reg  [17:0] voltage_in_mV;
    reg  [15:0] current_in_mA;
    wire [17:0] voltage_mV;
    wire [15:0] current_mA;
    wire [24:0] power_mW;
    wire [63:0] energy_mJ;
    integer passed_count;
    integer failed_count;

    energy_monitor dut (
        .clk(clk),
        .reset(reset),
        .sample_enable(sample_enable),
        .voltage_in_mV(voltage_in_mV),
        .current_in_mA(current_in_mA),
        .voltage_mV(voltage_mV),
        .current_mA(current_mA),
        .power_mW(power_mW),
        .energy_mJ(energy_mJ)
    );

    always #5 clk = ~clk;

    task apply_reset;
        begin
            @(negedge clk);
            reset = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            reset = 1'b0;
        end
    endtask

    task apply_inputs;
        input [17:0] test_voltage_mV;
        input [15:0] test_current_mA;
        begin
            @(negedge clk);
            voltage_in_mV = test_voltage_mV;
            current_in_mA = test_current_mA;
            #1;
        end
    endtask

    task apply_sample;
        input [17:0] test_voltage_mV;
        input [15:0] test_current_mA;
        begin
            @(negedge clk);
            voltage_in_mV = test_voltage_mV;
            current_in_mA = test_current_mA;
            sample_enable = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            sample_enable = 1'b0;
        end
    endtask

    task check_outputs;
        input [17:0] expected_voltage_mV;
        input [15:0] expected_current_mA;
        input [24:0] expected_power_mW;
        input [63:0] expected_energy_mJ;
        input integer test_number;
        input [8*40-1:0] test_name;
        begin
            if ((voltage_mV === expected_voltage_mV) &&
                (current_mA === expected_current_mA) &&
                (power_mW === expected_power_mW) &&
                (energy_mJ === expected_energy_mJ)) begin
                passed_count = passed_count + 1;
                $display(
                    "PASS: Test %0d - %0s",
                    test_number, test_name
                );
            end else begin
                failed_count = failed_count + 1;
                $display(
                    "FAIL: Test %0d - %0s; expected V=%0d mV I=%0d mA P=%0d mW E=%0d mJ; got V=%0d mV I=%0d mA P=%0d mW E=%0d mJ",
                    test_number, test_name,
                    expected_voltage_mV, expected_current_mA,
                    expected_power_mW, expected_energy_mJ,
                    voltage_mV, current_mA, power_mW, energy_mJ
                );
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        reset = 1'b0;
        sample_enable = 1'b0;
        voltage_in_mV = 18'd0;
        current_in_mA = 16'd0;
        passed_count = 0;
        failed_count = 0;

        apply_reset();
        check_outputs(
            18'd0, 16'd0, 25'd0, 64'd0,
            1, "reset clears energy"
        );

        apply_inputs(18'd230000, 16'd1000);
        check_outputs(
            18'd230000, 16'd1000, 25'd230000, 64'd0,
            2, "voltage and current pass-through"
        );
        check_outputs(
            18'd230000, 16'd1000, 25'd230000, 64'd0,
            3, "power calculation"
        );

        apply_sample(18'd230000, 16'd1000);
        check_outputs(
            18'd230000, 16'd1000, 25'd230000, 64'd230000,
            4, "first energy sample"
        );

        apply_sample(18'd230000, 16'd1000);
        check_outputs(
            18'd230000, 16'd1000, 25'd230000, 64'd460000,
            5, "second energy sample"
        );

        apply_inputs(18'd120000, 16'd750);
        check_outputs(
            18'd120000, 16'd750, 25'd90000, 64'd460000,
            6, "changed voltage and current"
        );

        apply_sample(18'd120000, 16'd750);
        check_outputs(
            18'd120000, 16'd750, 25'd90000, 64'd550000,
            7, "third energy sample"
        );

        apply_inputs(18'd1000, 16'd1000);
        @(posedge clk);
        #1;
        check_outputs(
            18'd1000, 16'd1000, 25'd1000, 64'd550000,
            8, "energy holds while sampling is disabled"
        );

        @(negedge clk);
        reset = 1'b1;
        @(posedge clk);
        #1;
        check_outputs(
            18'd1000, 16'd1000, 25'd1000, 64'd0,
            9, "reset during operation"
        );
        @(negedge clk);
        reset = 1'b0;

        $display(
            "TOTAL: %0d passed, %0d failed",
            passed_count, failed_count
        );
        $finish;
    end

endmodule
