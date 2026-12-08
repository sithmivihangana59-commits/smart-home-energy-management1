`timescale 1ns/1ps
module tb_smart_home_top;
reg clk=0,reset_n=0; reg [3:0] buttons=0;
reg [17:0] voltage=18'd230000; reg [15:0] current=16'd1000;
wire [7:0] seg,en; wire [6:0] led;
always #5 clk=~clk;
smart_home_top #(.CLK_HZ(1000),.REFRESH_HZ(1)) dut(
 .clk100(clk),.reset_n(reset_n),.buttons(buttons),
 .voltage_in_mV(voltage),.current_in_mA(current),
 .seg_n(seg),.digit_en_n(en),.led(led));
initial begin
 repeat(3) @(negedge clk); reset_n=1;
 repeat(5) @(negedge clk);
 if(led!==7'b0000001) $fatal(1,"neutral top status");
 if (^seg===1'bx || ^en===1'bx) $fatal(1,"unknown display outputs");
 if(dut.power_mW!==25'd230000) $fatal(1,"Member 01 power connection/scaling");
 repeat(1010) @(negedge clk);
 if(dut.energy_mJ!==64'd230000) $fatal(1,"one-second sample accumulation");
 buttons[0]=1'b1;
 repeat(25) @(negedge clk);
 if(dut.display_selection!==2'd1) $fatal(1,"center button should advance one page");
 if(dut.display_digits!==32'h00001000 || dut.display_decimal_points!==8'h08) $fatal(1,"current page conversion");
 repeat(100) @(negedge clk);
 if(dut.display_selection!==2'd1) $fatal(1,"held button must not repeat");
 buttons[0]=1'b0;
 repeat(25) @(negedge clk);
 buttons[0]=1'b1; repeat(25) @(negedge clk);
 if(dut.display_selection!==2'd2 || dut.display_digits!==32'h00230000 || dut.display_decimal_points!==8'h08) $fatal(1,"power page conversion");
 buttons[0]=0; repeat(25) @(negedge clk);
 buttons[0]=1; repeat(25) @(negedge clk);
 if(dut.display_selection!==2'd3 || dut.display_digits!==0 || dut.display_decimal_points!==0) $fatal(1,"energy page conversion");
 buttons[0]=0; repeat(25) @(negedge clk);
 buttons[1]=1; repeat(25) @(negedge clk);
 if(dut.display_selection!==2'd2) $fatal(1,"up button should move to previous page");
 buttons=0; repeat(25) @(negedge clk);
 buttons=4'b0011; repeat(25) @(negedge clk);
 if(dut.display_selection!==2'd2) $fatal(1,"simultaneous navigation should be ignored");
 buttons=0; repeat(25) @(negedge clk);
 buttons[1]=1; repeat(25) @(negedge clk);
 buttons=0; repeat(25) @(negedge clk);
 buttons[1]=1; repeat(25) @(negedge clk);
 if(dut.display_selection!==2'd0) $fatal(1,"previous page should reach page zero");
 buttons=0; repeat(25) @(negedge clk);
 buttons[1]=1; repeat(25) @(negedge clk);
 if(dut.display_selection!==2'd3) $fatal(1,"previous page should wrap zero to energy");
 force dut.energy_mJ=64'd360000000000000;
 #1; if(!dut.display_overflow || !led[1]) $fatal(1,"display overflow LED connection");
 release dut.energy_mJ;
 buttons=0; repeat(25) @(negedge clk);
 buttons[0]=1; repeat(25) @(negedge clk);
 if(dut.display_selection!==2'd0) $fatal(1,"next page should wrap energy to voltage");
 $display("PASS tb_smart_home_top (Member 01 display integration and UI)"); $finish;
end
endmodule
