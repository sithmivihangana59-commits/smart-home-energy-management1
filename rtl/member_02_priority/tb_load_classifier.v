
module tb_load_classifier;

    reg [2:0] load_request;

    wire [2:0] critical_load;
    wire [2:0] essential_load;
    wire [2:0] nonessential_load;

    load_classifier uut (
        .load_request(load_request),
        .critical_load(critical_load),
        .essential_load(essential_load),
        .nonessential_load(nonessential_load)
    );

    initial begin

        $display("Load Classification Test");

        $monitor("Input=%b Critical=%b Essential=%b NonEssential=%b",
                 load_request,
                 critical_load,
                 essential_load,
                 nonessential_load);

        load_request = 3'b000;
        #10;

        load_request = 3'b111;
        #10;

        load_request = 3'b100;
        #10;

        load_request = 3'b010;
        #10;

        load_request = 3'b001;
        #10;

        $display("Test Completed");

        $finish;
    end

endmodule
