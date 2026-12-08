`timescale 1ns/1ps
module tb_button_debouncer;
reg clk=0,reset=1,button=0; wire out;
always #5 clk=~clk;
button_debouncer #(.CLK_HZ(1000),.DEBOUNCE_MS(3)) dut(clk,reset,button,out);
initial begin
 repeat(2) @(negedge clk); reset=0;
 button=1; repeat(2) @(negedge clk); button=0; // short glitch
 repeat(5) @(negedge clk); if(out) $fatal(1,"glitch passed filter");
 button=1; repeat(8) @(negedge clk); if(!out) $fatal(1,"stable press not accepted");
 repeat(5) @(negedge clk); if(!out) $fatal(1,"output should remain a level");
 button=0; repeat(8) @(negedge clk); if(out) $fatal(1,"stable release not accepted");
 $display("PASS tb_button_debouncer"); $finish;
end
endmodule
