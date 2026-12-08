
module load_classifier (
    input wire [2:0] load_request,

    output wire [2:0] critical_load,
    output wire [2:0] essential_load,
    output wire [2:0] nonessential_load
);

    // Critical Load - Emergency Light
    assign critical_load = load_request & 3'b100;

    // Essential Load - Fan
    assign essential_load = load_request & 3'b010;

    // Non-essential Load - Additional Light
    assign nonessential_load = load_request & 3'b001;

endmodule
