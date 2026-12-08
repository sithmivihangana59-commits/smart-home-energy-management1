
module priority_manager (

    input wire [2:0] load_request,
    input wire [15:0] available_power,

    input wire [15:0] critical_power,
    input wire [15:0] essential_power,
    input wire [15:0] nonessential_power,

    output reg [2:0] load_enable_request

);

    reg [15:0] remaining_power;

    always @(*) begin

        // Initial values
        remaining_power = available_power;
        load_enable_request = 3'b000;

        // 1. Critical load
        if (load_request[2] &&
            critical_power <= remaining_power) begin

            load_enable_request[2] = 1'b1;
            remaining_power =
                remaining_power - critical_power;

        end

        // 2. Essential load
        if (load_request[1] &&
            essential_power <= remaining_power) begin

            load_enable_request[1] = 1'b1;
            remaining_power =
                remaining_power - essential_power;

        end

        // 3. Non-essential load
        if (load_request[0] &&
            nonessential_power <= remaining_power) begin

            load_enable_request[0] = 1'b1;
            remaining_power =
                remaining_power - nonessential_power;

        end

    end

endmodule
