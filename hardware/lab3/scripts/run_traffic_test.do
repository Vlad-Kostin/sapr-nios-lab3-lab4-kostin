onerror {quit -code 1}
transcript on
cd R:/
if {[file exists work]} {vdel -lib work -all}
vlib work
vmap work work
vlog -sv tb/traffic_phase_tb.sv
vsim -voptargs=+acc work.traffic_phase_tb -wlf traffic_phase.wlf
log /traffic_phase_tb/*
run -all
quit -code 0
