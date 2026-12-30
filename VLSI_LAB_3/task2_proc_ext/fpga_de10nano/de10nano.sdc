# Both clocks are push-buttons: a generous 1 MHz constraint. They are pressed one after the other.
create_clock -name mclock -period 1000.000 [get_ports {KEY[0]}]
create_clock -name pclock -period 1000.000 [get_ports {KEY[1]}]
set_clock_groups -asynchronous -group {mclock} -group {pclock}
derive_clock_uncertainty
