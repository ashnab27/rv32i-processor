# Run from the repository root in the ModelSim or Questa console.
if {![file isdirectory work]} { vlib work }
vmap work work
vlog {*}[glob *.v]
vsim -voptargs=+acc work.tb_processor
add wave sim:/tb_processor/clk sim:/tb_processor/reset
add wave -radix hexadecimal sim:/tb_processor/pc sim:/tb_processor/inst sim:/tb_processor/alu_result sim:/tb_processor/wb
run -all
