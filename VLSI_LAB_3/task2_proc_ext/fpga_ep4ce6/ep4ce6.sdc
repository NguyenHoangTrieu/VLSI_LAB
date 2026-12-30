create_clock -name clk_50m -period 20.000 [get_ports clk_50m]
# Debounced buttons used as clocks (at least 2^20 clk_50m periods between edges)
create_generated_clock -name mclock -source [get_ports clk_50m] -divide_by 1000 [get_registers {*u_deb1|pressed}]
create_generated_clock -name pclock -source [get_ports clk_50m] -divide_by 1000 [get_registers {*u_deb2|pressed}]
# The two buttons are pressed one after the other; the UART samples the bus 6 clocks after pclock
set_clock_groups -asynchronous -group {clk_50m} -group {mclock} -group {pclock}
derive_clock_uncertainty
set_false_path -from [get_ports {rst_btn_n key1_n key2_n}]
set_false_path -to [get_ports {led_n[*] uart_tx}]
