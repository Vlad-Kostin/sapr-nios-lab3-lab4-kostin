onerror {error "Simulation script failed"}
onbreak {error "Simulation stopped on break"}
cd Q:/
transcript on
if {[file exists work]} {vdel -lib work -all}
vlib work
vmap work work
vlog -sv rtl/apb_slave.sv rtl/apb_top.sv rtl/apb_avalon_bridge.sv tb/apb_avalon_bridge_tb.sv
vsim -voptargs=+acc work.apb_avalon_bridge_tb -wlf apb_bridge.wlf
log /apb_avalon_bridge_tb/*
run 2 us
if {[examine -radix unsigned /apb_avalon_bridge_tb/passed] != 1} {error "APB bridge test failed"}
puts "PASS: Avalon-MM to APB bridge"
