# PYNQ-Z2, xc7z020clg400-1

# 125 MHz board clock
set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -name clk -period 8.000 [get_ports clk]

# BTN0 to BTN2
set_property -dict {PACKAGE_PIN D19 IOSTANDARD LVCMOS33} [get_ports reset_btn]
set_property -dict {PACKAGE_PIN D20 IOSTANDARD LVCMOS33} [get_ports up_btn]
set_property -dict {PACKAGE_PIN L20 IOSTANDARD LVCMOS33} [get_ports down_btn]

# Display segments a to g on Pmod B, active low
set_property -dict {PACKAGE_PIN W14 IOSTANDARD LVCMOS33} [get_ports {segment[0]}]
set_property -dict {PACKAGE_PIN Y14 IOSTANDARD LVCMOS33} [get_ports {segment[1]}]
set_property -dict {PACKAGE_PIN T11 IOSTANDARD LVCMOS33} [get_ports {segment[2]}]
set_property -dict {PACKAGE_PIN T10 IOSTANDARD LVCMOS33} [get_ports {segment[3]}]
set_property -dict {PACKAGE_PIN V16 IOSTANDARD LVCMOS33} [get_ports {segment[4]}]
set_property -dict {PACKAGE_PIN W16 IOSTANDARD LVCMOS33} [get_ports {segment[5]}]
set_property -dict {PACKAGE_PIN V12 IOSTANDARD LVCMOS33} [get_ports {segment[6]}]

# Digit selects on Pmod A, active low, digit[0] on the right
set_property -dict {PACKAGE_PIN Y18 IOSTANDARD LVCMOS33} [get_ports {digit[0]}]
set_property -dict {PACKAGE_PIN Y19 IOSTANDARD LVCMOS33} [get_ports {digit[1]}]
set_property -dict {PACKAGE_PIN Y16 IOSTANDARD LVCMOS33} [get_ports {digit[2]}]
set_property -dict {PACKAGE_PIN Y17 IOSTANDARD LVCMOS33} [get_ports {digit[3]}]

# Buttons are asynchronous and end in synchronizers; the display is read by eye.
set_false_path -from [get_ports {reset_btn up_btn down_btn}]
set_false_path -to   [get_ports {segment[*] digit[*]}]
