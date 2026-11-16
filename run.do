vlib work
vlog alu_decoder.v main_decoder.v control.v tb_control.v
vsim -voptargs=+acc work.tb_control
add wave *
run -all
#quit -sim
