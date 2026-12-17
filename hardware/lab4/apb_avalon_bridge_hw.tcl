package require -exact qsys 13.0

set_module_property NAME apb_avalon_bridge
set_module_property VERSION 1.0
set_module_property DISPLAY_NAME "Avalon-MM to APB register bridge"
set_module_property DESCRIPTION "Bridges a Nios II Avalon-MM data master to the APB slave from laboratory work 2."
set_module_property INSTANTIATE_IN_SYSTEM_MODULE true
set_module_property EDITABLE true
set_module_property ANALYZE_HDL AUTO

add_fileset QUARTUS_SYNTH QUARTUS_SYNTH "" ""
set_fileset_property QUARTUS_SYNTH TOP_LEVEL apb_avalon_bridge
set_fileset_property QUARTUS_SYNTH ENABLE_RELATIVE_INCLUDE_PATHS false
add_fileset_file apb_avalon_bridge.sv SYSTEM_VERILOG PATH rtl/apb_avalon_bridge.sv TOP_LEVEL_FILE
add_fileset_file apb_top.sv SYSTEM_VERILOG PATH rtl/apb_top.sv
add_fileset_file apb_slave.sv SYSTEM_VERILOG PATH rtl/apb_slave.sv

add_interface clock clock end
set_interface_property clock ENABLED true
add_interface_port clock clk clk Input 1

add_interface reset reset end
set_interface_property reset associatedClock clock
set_interface_property reset ENABLED true
add_interface_port reset reset_n reset_n Input 1

add_interface s0 avalon end
set_interface_property s0 addressUnits WORDS
set_interface_property s0 associatedClock clock
set_interface_property s0 associatedReset reset
set_interface_property s0 readLatency 0
set_interface_property s0 readWaitTime 0
set_interface_property s0 writeWaitTime 0
set_interface_property s0 ENABLED true
add_interface_port s0 address address Input 2
add_interface_port s0 read read Input 1
add_interface_port s0 write write Input 1
add_interface_port s0 writedata writedata Input 32
add_interface_port s0 byteenable byteenable Input 4
add_interface_port s0 readdata readdata Output 32
add_interface_port s0 waitrequest waitrequest Output 1
