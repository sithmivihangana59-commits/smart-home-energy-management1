# Module interfaces

All sequential modules use rising-edge `clk`; synchronous active-high `reset` clears state. No module depends on another member's unavailable RTL.

## `seven_segment_driver`

Inputs: `clk`, `reset` (1 bit); `digits` (32 bits, eight hexadecimal nibbles, nibble 0 at the rightmost digit); `decimal_points` (8 bits, active-high request, bit 0 rightmost). Outputs: `seg_n` (8 bits `{dp,g,f,e,d,c,b,a}`, active-low); `digit_en_n` (8 bits, active-low digit enables). Parameters: `CLK_HZ`, `REFRESH_HZ`; each digit is selected at `REFRESH_HZ` scans/second. No external dependencies.

## `display_controller`

Combinational inputs: `selection` (2 bits: 0 voltage, 1 current, 2 power, 3 energy), `voltage_mV`, `current_mA`, `power_mW` (unsigned 32-bit), `energy_Wh` (unsigned 64-bit). Outputs: `digits` (32-bit packed decimal nibbles), `decimal_points` (8-bit active-high), `overflow` (1 bit). All inputs display as unsigned decimal, eight digit positions, least significant first in nibble index 0. Voltage/current/power assert the decimal point on digit index 3 (from the right), converting mV/mA/mW into V/A/W. Energy is whole Wh. Values over 99,999,999 assert overflow and display the least significant eight digits. Combinational; no reset or dependencies.

## `button_debouncer`

Inputs: `clk`, `reset`, asynchronous `button_in` (1 bit). Output: `button_out` (1-bit stable level; one asserted level per held press, not a pulse). Parameters: `CLK_HZ`, `DEBOUNCE_MS`. Synchronizer plus stable-time filter. No dependencies.

## `status_indicator`

Inputs: `normal`, `overload`, `critical`, `display_overflow` (1 bit each), `load_status` (3 bits; provisional load[2]=emergency light, load[1]=fan, load[0]=additional light). Output: `led` (7 bits `{load_status, critical_led, overload_led, overflow_led, normal_led}`). Priority is critical > overload > display overflow > normal; status LEDs are one-hot and load LEDs remain independently visible. Combinational; load/system-status meaning still requires group confirmation.

## `smart_home_top`

Inputs: `clk100` (100 MHz), active-low `reset_n` (internally inverted to synchronous active-high reset), `buttons` (4 bits raw asynchronous controls; `[0]` center advances page, `[1]` up moves to previous page, `[2:3]` reserved), `voltage_in_mV` (18 bits), `current_in_mA` (16 bits). Member 01 sensor adapter is digital pass-through and has no physical ADC. Outputs: `seg_n` and `digit_en_n` (8 bits active-low display), `led` (7 bits: `[0]` normal, `[1]` overflow, `[2]` overload, `[3]` critical, `[4]` additional light, `[5]` fan, `[6]` emergency light). Parameters `CLK_HZ` (default 100,000,000), `REFRESH_HZ` (default 1,000). Instantiates Member 01 energy monitor, one-second sample pulse generator, display controller/driver, four debouncers, page selection, and status indicator. Member 02/03 statuses/load remain neutral pending actual interfaces. Measurement input buses have no physical pin assignment pending a sensor/ADC design.
