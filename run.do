vlib work
vlog ALU.v tb_ALU.v
vsim -voptargs=+acc work.tb_ALU
add wave *
run -all
#quit -sim