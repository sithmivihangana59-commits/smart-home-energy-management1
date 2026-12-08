`timescale 1ns/1ps
// Status priority is critical > overload > display overflow > normal.
// load_status[2:0] follows E-light, fan, extra light.
module status_indicator(
    input wire normal, input wire overload, input wire critical, input wire display_overflow,
    input wire [2:0] load_status,
    output wire [6:0] led
);
    wire status_critical = critical;
    wire status_overload = ~critical & overload;
    wire status_overflow = ~critical & ~overload & display_overflow;
    wire status_normal = ~critical & ~overload & ~display_overflow & normal;
    assign led = {load_status, status_critical, status_overload, status_overflow, status_normal};
endmodule
