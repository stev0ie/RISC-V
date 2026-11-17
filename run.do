vlib work
vlog -sv ALU.v alu_decoder.v main_decoder.v control.v regfile.v imemory.v dmemory.v datapath.v tb_processor.sv
vsim -voptargs=+acc work.testbench
add wave *
run -all
