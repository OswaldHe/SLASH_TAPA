# Same physical net as user_clk once the wizard is reprogrammed; bound the crossing to one kernel period.
set_max_delay -datapath_only -from [get_clocks clkout1_primitive_2] -to [get_clocks user_clk] 3.333
set_max_delay -datapath_only -from [get_clocks user_clk] -to [get_clocks clkout1_primitive_2] 3.333
