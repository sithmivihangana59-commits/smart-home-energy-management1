
module mode_selector (
    input  wire       automatic_mode,
    input  wire [2:0] priority_loads,
    input  wire [2:0] manual_loads,
    output reg  [2:0] selected_loads
);

always @(*) begin
    if (automatic_mode)
        selected_loads = priority_loads;
    else
        selected_loads = manual_loads;
end

endmodule
