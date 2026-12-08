# Integration and tool guide

## Interfaces still needed

Member 01 RTL was imported unchanged from `feature/energy-monitoring` commit `76a3a3f`. Its `energy_monitor` inputs are 18-bit mV, 16-bit mA, `clk`, active-high `reset`, and a one-cycle `sample_enable` pulse. Outputs are 18-bit mV, 16-bit mA, 25-bit mW, and 64-bit mJ. The top generates one sample pulse per `CLK_HZ` cycles (one second at 100 MHz), converts energy with `energy_Wh = energy_mJ / 3,600,000`, then passes the 64-bit whole-Wh value to `display_controller`. The adapter is digital pass-through; the project still needs an actual sensor/ADC source for the top-level input buses. Members 02/03 must provide module sources, reset polarity/timing, clock assumptions, and agreed status/load signals. Current status inputs are provisional neutral constants; confirm load order and priority with the group.

## Icarus commands

Run from the project root; each command compiles a testbench and only its required source files:

```powershell
iverilog -g2012 -s tb_seven_segment_driver -o sim/member_04/tb_seven_segment_driver.vvp src/member_04_display_integration/seven_segment_driver.v sim/member_04/tb_seven_segment_driver.v
vvp sim/member_04/tb_seven_segment_driver.vvp
iverilog -g2012 -s tb_display_controller -o sim/member_04/tb_display_controller.vvp src/member_04_display_integration/display_controller.v sim/member_04/tb_display_controller.v
vvp sim/member_04/tb_display_controller.vvp
iverilog -g2012 -s tb_button_debouncer -o sim/member_04/tb_button_debouncer.vvp src/member_04_display_integration/button_debouncer.v sim/member_04/tb_button_debouncer.v
vvp sim/member_04/tb_button_debouncer.vvp
iverilog -g2012 -s tb_status_indicator -o sim/member_04/tb_status_indicator.vvp src/member_04_display_integration/status_indicator.v sim/member_04/tb_status_indicator.v
vvp sim/member_04/tb_status_indicator.vvp
iverilog -g2012 -s tb_smart_home_top -o sim/member_04/tb_smart_home_top.vvp src/member_04_display_integration/seven_segment_driver.v src/member_04_display_integration/button_debouncer.v src/member_04_display_integration/display_controller.v src/member_04_display_integration/status_indicator.v src/member_04_display_integration/smart_home_top.v src/member_01_energy/sensor_input_adapter.v src/member_01_energy/power_calculator.v src/member_01_energy/energy_accumulator.v src/member_01_energy/energy_monitor.v sim/member_04/tb_smart_home_top.v
vvp sim/member_04/tb_smart_home_top.vvp
```

## Vivado 2026.2 steps

1. Create a new RTL project. Select Nexys A7-100T from installed board files, or part `xc7a100tcsg324-1` (Artix-7 XC7A100T, CSG324 package, -1 speed grade).
2. Add selected synthesizable Verilog files from `src/` as design sources. Add each testbench from `sim/member_04/` via **Add Sources > Add or Create Simulation Sources**.
3. Add `constraints/nexys_a7_100t.xdc` under constraints. It maps `clk100`, active-low `reset_n`, four buttons, seven LEDs, seven-segment cathodes, and eight digit enables from Digilent's official Nexys A7-100T master XDC. `voltage_in_mV` and `current_in_mA` have no pin mappings because Member 01 has no physical ADC interface. Define/connect the sensor hardware before bitstream generation; do not use guessed mappings. Confirm the board variant and inspect Vivado I/O/DRC reports. The XDC includes a 10 ns clock constraint.
4. Set `smart_home_top` as top. Run synthesis and resolve errors/warnings; run implementation and review timing and DRC; then generate the bitstream. Hardware validation requires the actual board and programming step.

XDC locations are copied from Digilent's Nexys-A7-100T-Master.xdc, cited in the XDC comments. They still require validation in Vivado. Member 01 display data is connected; Member 02/03 status/load interfaces and the physical sensor/ADC source remain pending.
