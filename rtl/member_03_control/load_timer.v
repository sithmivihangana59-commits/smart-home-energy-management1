
module load_timer #(
    parameter integer TIMER_COUNT = 100000000
)(
    input  wire clk,
    input  wire reset,
    input  wire enable,
    output reg  control_tick
);

reg [31:0] counter;

always @(posedge clk or posedge reset) begin

    if (reset) begin
        counter      <= 32'd0;
        control_tick <= 1'b0;
    end

    else begin
        control_tick <= 1'b0;

        if (enable) begin

            if (counter >= TIMER_COUNT - 1) begin
                counter      <= 32'd0;
                control_tick <= 1'b1;
            end

            else begin
                counter <= counter + 1'b1;
            end

        end

        else begin
            counter <= 32'd0;
        end

    end

end

endmodule
