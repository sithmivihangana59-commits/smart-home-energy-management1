
module load_fsm (

    input  wire       clk,
    input  wire       reset,
    input  wire       control_tick,

    input  wire [2:0] desired_loads,

    output reg  [2:0] load_status,
    output reg  [1:0] current_state

);

localparam IDLE             = 2'b00;
localparam LOAD_SHEDDING    = 2'b01;
localparam LOAD_RESTORATION = 2'b10;

always @(posedge clk or posedge reset) begin

    if (reset) begin
        current_state <= IDLE;
        load_status   <= 3'b100;
    end

    else if (control_tick) begin

        if (load_status == desired_loads) begin

            current_state <= IDLE;

        end

        else if ((load_status & ~desired_loads) != 3'b000) begin

            current_state <= LOAD_SHEDDING;

            if (load_status[0] && !desired_loads[0])
                load_status[0] <= 1'b0;

            else if (load_status[1] && !desired_loads[1])
                load_status[1] <= 1'b0;

            else if (load_status[2] && !desired_loads[2])
                load_status[2] <= 1'b0;

        end

        else begin

            current_state <= LOAD_RESTORATION;

            if (!load_status[2] && desired_loads[2])
                load_status[2] <= 1'b1;

            else if (!load_status[1] && desired_loads[1])
                load_status[1] <= 1'b1;

            else if (!load_status[0] && desired_loads[0])
                load_status[0] <= 1'b1;

        end

    end

end

endmodule
