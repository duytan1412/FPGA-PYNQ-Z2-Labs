# PYNQ-Z2, xc7z020clg400-1

# 125 MHz board clock
set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -name clk -period 8.000 [get_ports clk]

# BTN0 and LD0 to LD3
set_property -dict {PACKAGE_PIN D19 IOSTANDARD LVCMOS33} [get_ports reset_btn]
set_property -dict {PACKAGE_PIN R14 IOSTANDARD LVCMOS33} [get_ports {led[0]}]
set_property -dict {PACKAGE_PIN P14 IOSTANDARD LVCMOS33} [get_ports {led[1]}]
set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} [get_ports {led[2]}]
set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33} [get_ports {led[3]}]

# The button is asynchronous and ends in a synchronizer; LEDs are read by eye.
set_false_path -from [get_ports reset_btn]
set_false_path -to   [get_ports {led[*]}]
