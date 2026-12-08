`timescale 1ns/1ps
module tb_status_indicator;
reg n,o,c,ov; reg [2:0] loads; wire [6:0] led;
status_indicator dut(n,o,c,ov,loads,led);
initial begin
 n=1;o=0;c=0;ov=0;loads=3'b010; #1; if(led!==7'b0100001) $fatal(1,"normal/load indication");
 n=0;o=0;c=0;ov=1;loads=0; #1; if(led!==7'b0000010) $fatal(1,"overflow indication");
 n=0;o=1;c=0;ov=0;loads=0; #1; if(led!==7'b0000100) $fatal(1,"overload indication");
 n=0;o=0;c=1;ov=0;loads=4; #1; if(led!==7'b1001000) $fatal(1,"critical indication");
 n=1;o=1;c=0;ov=1;loads=0; #1; if(led!==7'b0000100) $fatal(1,"overload priority");
 n=1;o=1;c=1;ov=1;loads=0; #1; if(led!==7'b0001000) $fatal(1,"critical priority");
 n=0;o=0;c=0;ov=0;loads=0; #1; if(led!==7'b0000000) $fatal(1,"no status indication");
 $display("PASS tb_status_indicator"); $finish;
end
endmodule
