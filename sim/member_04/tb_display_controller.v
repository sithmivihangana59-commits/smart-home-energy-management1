`timescale 1ns/1ps
module tb_display_controller;
reg [1:0] sel; reg [31:0] v=12345,c=678,p=900000001; reg [63:0] e=123456789;
wire [31:0] d; wire [7:0] dp; wire ov;
display_controller dut(sel,v,c,p,e,d,dp,ov);
initial begin
 sel=0; #1; if(d!==32'h00012345 || dp!==8'h08 || ov) $fatal(1,"voltage conversion");
 sel=1; #1; if(d!==32'h00000678 || dp!==8'h08) $fatal(1,"current conversion");
 sel=2; #1; if(d!==32'h00000001 || !ov) $fatal(1,"power overflow");
 sel=3; #1; if(d!==32'h23456789 || !ov || dp!==0) $fatal(1,"energy conversion");
 e=64'd4294967296; #1; if(d!==32'h94967296 || !ov || dp!==0) $fatal(1,"64-bit energy conversion");
 $display("PASS tb_display_controller"); $finish;
end
endmodule
