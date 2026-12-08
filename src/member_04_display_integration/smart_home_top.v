`timescale 1ns/1ps
// Nexys A7-100T UI top. Member 01 digital measurements are connected;
// Member 02/03 status/load interfaces are pending.
module smart_home_top #(
    parameter integer CLK_HZ=100000000,
    parameter integer REFRESH_HZ=1000
)(
    input wire clk100, input wire reset_n,
    input wire [3:0] buttons,
    input wire [17:0] voltage_in_mV,
    input wire [15:0] current_in_mA,
    output wire [7:0] seg_n, output wire [7:0] digit_en_n,
    output wire [6:0] led
);
    wire reset = ~reset_n;
    wire [3:0] debounced;
    wire [17:0] voltage_mV;
    wire [15:0] current_mA;
    wire [24:0] power_mW;
    wire [63:0] energy_mJ;
    wire [63:0] energy_Wh;
    wire [31:0] display_digits;
    wire [7:0] display_decimal_points;
    wire display_overflow;
    reg sample_enable;
    localparam integer SAMPLE_CW = (CLK_HZ < 2) ? 1 : $clog2(CLK_HZ);
    reg [SAMPLE_CW-1:0] sample_counter;
    genvar b;
    generate for (b=0;b<4;b=b+1) begin: button_sync
        button_debouncer #(.CLK_HZ(CLK_HZ)) db(.clk(clk100),.reset(reset),.button_in(buttons[b]),.button_out(debounced[b]));
    end endgenerate
    // Member 01 requires one sample pulse per second; generate it from clk100.
    always @(posedge clk100) begin
        if (reset) begin sample_counter <= 0; sample_enable <= 1'b0; end
        else if (sample_counter == CLK_HZ-1) begin
            sample_counter <= 0;
            sample_enable <= 1'b1;
        end else begin
            sample_counter <= sample_counter + 1'b1;
            sample_enable <= 1'b0;
        end
    end
    // BTN center advances page; BTN up goes back. Other two keys are reserved.
    // The page selector directly selects voltage/current/power/energy pages.
    reg [3:0] buttons_d;
    reg [1:0] display_selection;
    always @(posedge clk100) begin
        if (reset) begin buttons_d <= 4'b0000; display_selection <= 2'd0; end
        else begin
            buttons_d <= debounced;
            if (debounced[0] && !buttons_d[0] && !(debounced[1] && !buttons_d[1]))
                display_selection <= display_selection + 1'b1;
            else if (debounced[1] && !buttons_d[1] && !(debounced[0] && !buttons_d[0]))
                display_selection <= display_selection - 1'b1;
        end
    end
    // Member 01 source interface verified at commit 76a3a3f.
    energy_monitor energy_monitor_inst(
        .clk(clk100), .reset(reset), .sample_enable(sample_enable),
        .voltage_in_mV(voltage_in_mV), .current_in_mA(current_in_mA),
        .voltage_mV(voltage_mV), .current_mA(current_mA),
        .power_mW(power_mW), .energy_mJ(energy_mJ));
    // Member 01 energy is mJ. Each external sample represents 1 s, so
    // 3,600,000 mJ = 1 Wh. Keep the conversion 64-bit to retain overflow info.
    assign energy_Wh = energy_mJ / 64'd3600000;
    display_controller display_controller_inst(
        .selection(display_selection),
        .voltage_mV({14'b0, voltage_mV}),
        .current_mA({16'b0, current_mA}),
        .power_mW({7'b0, power_mW}),
        .energy_Wh(energy_Wh),
        .digits(display_digits),
        .decimal_points(display_decimal_points),
        .overflow(display_overflow));
    seven_segment_driver #(.CLK_HZ(CLK_HZ),.REFRESH_HZ(REFRESH_HZ)) display(
        .clk(clk100),.reset(reset),.digits(display_digits),.decimal_points(display_decimal_points),
        .seg_n(seg_n),.digit_en_n(digit_en_n));
    status_indicator status(.normal(1'b1),.overload(1'b0),.critical(1'b0),
        .display_overflow(display_overflow),.load_status(3'b000),.led(led));
endmodule
