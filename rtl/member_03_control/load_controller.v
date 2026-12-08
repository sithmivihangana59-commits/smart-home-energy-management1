
module load_controller #(
    parameter integer CONTROL_INTERVAL_CYCLES = 100000000
)(
    input  wire       clk,
    input  wire       reset,
    input  wire       automatic_mode,

    input  wire [2:0] priority_loads,
    input  wire [2:0] manual_loads,

    output wire [2:0] load_status,
    output wire [2:0] relay_control,
    output wire [1:0] fsm_state
);

wire [2:0] selected_loads;
wire [2:0] safe_desired_loads;
wire control_tick;

// Automatic or Manual mode selection
mode_selector u_mode_selector (
    .automatic_mode(automatic_mode),
    .priority_loads(priority_loads),
    .manual_loads(manual_loads),
    .selected_loads(selected_loads)
);

// Keep critical load ON
assign safe_desired_loads = {1'b1, selected_loads[1:0]};

// Timer module
load_timer #(
    .TIMER_COUNT(CONTROL_INTERVAL_CYCLES)
) u_load_timer (
    .clk(clk),
    .reset(reset),
    .enable(1'b1),
    .control_tick(control_tick)
);

// FSM module
load_fsm u_load_fsm (
    .clk(clk),
    .reset(reset),
    .control_tick(control_tick),
    .desired_loads(safe_desired_loads),
    .load_status(load_status),
    .current_state(fsm_state)
);

// Logical output
assign relay_control = load_status;

endmodule
