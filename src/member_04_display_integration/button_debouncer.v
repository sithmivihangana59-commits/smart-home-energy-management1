`timescale 1ns/1ps
// Two-flop synchronizer followed by a stable-time filter; output is a level.
module button_debouncer #(
    parameter integer CLK_HZ=100000000,
    parameter integer DEBOUNCE_MS=20
)(input wire clk, input wire reset, input wire button_in, output reg button_out);
    localparam integer COUNT_MAX = ((CLK_HZ/1000)*DEBOUNCE_MS) < 1 ? 1 : ((CLK_HZ/1000)*DEBOUNCE_MS);
    localparam integer CW=$clog2(COUNT_MAX+1);
    reg sync1, sync2;
    reg [CW-1:0] count;
    always @(posedge clk) begin
        if (reset) begin sync1<=0; sync2<=0; button_out<=0; count<=0; end
        else begin
            sync1<=button_in; sync2<=sync1;
            if (sync2 == button_out) count<=0;
            else if (count == COUNT_MAX-1) begin button_out<=sync2; count<=0; end
            else count<=count+1'b1;
        end
    end
endmodule
