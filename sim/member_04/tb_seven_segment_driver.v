`timescale 1ns/1ps
module tb_seven_segment_driver;
reg clk=0, reset=0; reg [31:0] digits=32'h76543210; reg [7:0] dp=8'hA5; wire [7:0] seg_n,en;
always #5 clk=~clk;
seven_segment_driver #(.CLK_HZ(8),.REFRESH_HZ(1)) dut(clk,reset,digits,dp,seg_n,en);
integer seen=0, cycles=0, index;
reg [6:0] expected;
function [6:0] hex_pattern;
 input [3:0] value;
 begin
  case(value)
   4'h0:hex_pattern=7'b1000000; 4'h1:hex_pattern=7'b1111001;
   4'h2:hex_pattern=7'b0100100; 4'h3:hex_pattern=7'b0110000;
   4'h4:hex_pattern=7'b0011001; 4'h5:hex_pattern=7'b0010010;
   4'h6:hex_pattern=7'b0000010; 4'h7:hex_pattern=7'b1111000;
   4'h8:hex_pattern=7'b0000000; 4'h9:hex_pattern=7'b0010000;
   4'hA:hex_pattern=7'b0001000; 4'hB:hex_pattern=7'b0000011;
   4'hC:hex_pattern=7'b1000110; 4'hD:hex_pattern=7'b0100001;
   4'hE:hex_pattern=7'b0000110; default:hex_pattern=7'b0001110;
  endcase
 end
endfunction
task check_frame;
 begin
  seen=0; cycles=0;
  while(seen!=255 && cycles<30) begin
   @(negedge clk); #1; cycles=cycles+1;
   case(en)
    8'hfe:index=0; 8'hfd:index=1; 8'hfb:index=2; 8'hf7:index=3;
    8'hef:index=4; 8'hdf:index=5; 8'hbf:index=6; 8'h7f:index=7;
    default:$fatal(1,"invalid active-low digit enable %h",en);
   endcase
   expected=hex_pattern(digits[index*4 +: 4]);
   if(seg_n[6:0]!==expected) $fatal(1,"encoding mismatch nibble=%h seg=%b expected=%b",digits[index*4 +: 4],seg_n[6:0],expected);
   if(seg_n[7]!==~dp[index]) $fatal(1,"decimal point polarity mismatch at digit %0d",index);
   seen=seen | (1 << index);
  end
  if(seen!=255) $fatal(1,"not all eight digits scanned");
 end
endtask
initial begin
 #1; reset=1; #1;
 if(seg_n!==8'hFF || en!==8'hFF) $fatal(1,"display should be blank during reset");
 repeat(2) @(posedge clk); reset=0;
 check_frame();
 digits=32'hFEDCBA98;
 check_frame();
 $display("PASS tb_seven_segment_driver (all hex digits and decimal point polarity)"); $finish;
end
endmodule
