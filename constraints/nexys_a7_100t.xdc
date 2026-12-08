# Nexys A7-100T pin assignments transcribed from Digilent's official master XDC.
# Source: https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc
# Top-level port names and vector ordering must match smart_home_top.v.

# 100 MHz input clock
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports {clk100}]
create_clock -add -name sys_clk_pin -period 10.000 -waveform {0 5} [get_ports {clk100}]

# Active-low CPU reset button; smart_home_top inverts reset_n internally.
set_property -dict { PACKAGE_PIN C12 IOSTANDARD LVCMOS33 } [get_ports {reset_n}]

# User buttons: buttons[0]=center (next page), [1]=up (previous page),
# [2]=left and [3]=right (reserved by current UI).
set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports {buttons[0]}]
set_property -dict { PACKAGE_PIN M18 IOSTANDARD LVCMOS33 } [get_ports {buttons[1]}]
set_property -dict { PACKAGE_PIN P17 IOSTANDARD LVCMOS33 } [get_ports {buttons[2]}]
set_property -dict { PACKAGE_PIN M17 IOSTANDARD LVCMOS33 } [get_ports {buttons[3]}]

# Seven-segment cathodes, seg_n[7:0]={dp,g,f,e,d,c,b,a}; active-low.
set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } [get_ports {seg_n[0]}] ;# CA / a
set_property -dict { PACKAGE_PIN R10 IOSTANDARD LVCMOS33 } [get_ports {seg_n[1]}] ;# CB / b
set_property -dict { PACKAGE_PIN K16 IOSTANDARD LVCMOS33 } [get_ports {seg_n[2]}] ;# CC / c
set_property -dict { PACKAGE_PIN K13 IOSTANDARD LVCMOS33 } [get_ports {seg_n[3]}] ;# CD / d
set_property -dict { PACKAGE_PIN P15 IOSTANDARD LVCMOS33 } [get_ports {seg_n[4]}] ;# CE / e
set_property -dict { PACKAGE_PIN T11 IOSTANDARD LVCMOS33 } [get_ports {seg_n[5]}] ;# CF / f
set_property -dict { PACKAGE_PIN L18 IOSTANDARD LVCMOS33 } [get_ports {seg_n[6]}] ;# CG / g
set_property -dict { PACKAGE_PIN H15 IOSTANDARD LVCMOS33 } [get_ports {seg_n[7]}] ;# DP

# Eight active-low digit enables. Bit 0 is the rightmost digit.
set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports {digit_en_n[0]}]
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports {digit_en_n[1]}]
set_property -dict { PACKAGE_PIN T9 IOSTANDARD LVCMOS33 } [get_ports {digit_en_n[2]}]
set_property -dict { PACKAGE_PIN J14 IOSTANDARD LVCMOS33 } [get_ports {digit_en_n[3]}]
set_property -dict { PACKAGE_PIN P14 IOSTANDARD LVCMOS33 } [get_ports {digit_en_n[4]}]
set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS33 } [get_ports {digit_en_n[5]}]
set_property -dict { PACKAGE_PIN K2 IOSTANDARD LVCMOS33 } [get_ports {digit_en_n[6]}]
set_property -dict { PACKAGE_PIN U13 IOSTANDARD LVCMOS33 } [get_ports {digit_en_n[7]}]

# Status/load LEDs: led[0]=normal, [1]=display overflow, [2]=overload,
# [3]=critical, [4]=load[0] additional light, [5]=load[1] fan,
# [6]=load[2] emergency light.
set_property -dict { PACKAGE_PIN H17 IOSTANDARD LVCMOS33 } [get_ports {led[0]}]
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } [get_ports {led[1]}]
set_property -dict { PACKAGE_PIN J13 IOSTANDARD LVCMOS33 } [get_ports {led[2]}]
set_property -dict { PACKAGE_PIN N14 IOSTANDARD LVCMOS33 } [get_ports {led[3]}]
set_property -dict { PACKAGE_PIN R18 IOSTANDARD LVCMOS33 } [get_ports {led[4]}]
set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports {led[5]}]
set_property -dict { PACKAGE_PIN U17 IOSTANDARD LVCMOS33 } [get_ports {led[6]}]

# voltage_in_mV[17:0] and current_in_mA[15:0] are digital inputs from a
# future sensor/ADC interface. Member 01 has no physical ADC interface, so no
# board pins are assigned to these buses. Complete the external sensor design
# and verified pin plan before implementation/bitstream generation.
