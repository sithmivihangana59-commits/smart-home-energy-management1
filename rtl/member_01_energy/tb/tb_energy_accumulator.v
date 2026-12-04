`timescale 1ns/1ps

module tb_energy_accumulator;

    reg         clk;
    reg         reset;
    reg         sample_enable;
    reg  [24:0] power_mW;
    wire [63:0] energy_mJ;
    integer passed_count;
    integer failed_count;

    energy_accumulator dut (
        .clk(clk),
        .reset(reset),
        .sample_enable(sample_enable),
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

    task apply_sample;
        input [24:0] sample_power_mW;
        begin
            @(negedge clk);
            power_mW = sample_power_mW;
            sample_enable = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            sample_enable = 1'b0;
        end
    endtask

    task check_result;
        input [63:0] expected_energy_mJ;
        input integer test_number;
        input [8*32-1:0] test_name;
        begin
            if (energy_mJ === expected_energy_mJ) begin
                passed_count = passed_count + 1;
                $display(
                    "PASS: Test %0d - %0s (energy=%0d mJ)",
                    test_number, test_name, energy_mJ
                );
            end else begin
                failed_count = failed_count + 1;
                $display(
                    "FAIL: Test %0d - %0s (expected=%0d mJ, actual=%0d mJ)",
                    test_number, test_name, expected_energy_mJ, energy_mJ
                );
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        reset = 1'b0;
        sample_enable = 1'b0;
        power_mW = 25'd0;
        passed_count = 0;
        failed_count = 0;

        apply_reset();
        check_result(64'd0, 1, "reset clears energy");

        apply_sample(25'd230000);
        check_result(64'd230000, 2, "one sample");

        apply_reset();
        apply_sample(25'd230000);
        apply_sample(25'd230000);
        apply_sample(25'd230000);
        check_result(64'd690000, 3, "three separate samples");

        @(negedge clk);
        power_mW = 25'd500000;
        repeat (2) begin
            @(posedge clk);
            #1;
        end
        check_result(64'd690000, 4, "disabled sample holds energy");

        @(negedge clk);
        reset = 1'b1;
        sample_enable = 1'b1;
        power_mW = 25'd230000;
        @(posedge clk);
        #1;
        @(negedge clk);
        reset = 1'b0;
        sample_enable = 1'b0;
        check_result(64'd0, 5, "reset takes priority");

        apply_sample(25'd230000);
        check_result(64'd230000, 6, "accumulation after reset");

        @(negedge clk);
        dut.energy_mJ = 64'hFFFF_FFFF_FFFF_FFF0;
        power_mW = 25'd230000;
        apply_sample(25'd230000);
        check_result(
            64'hFFFF_FFFF_FFFF_FFFF,
            7,
            "overflow saturates"
        );

        $display(
            "TOTAL: %0d passed, %0d failed",
            passed_count, failed_count
        );
        $finish;
    end

endmodule
