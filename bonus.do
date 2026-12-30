# From the repository root run: do bonus.do
# Other selections: do bonus.do full / do bonus.do compare / do bonus.do predictor
if {[info exists 1]} {set mode $1} else {set mode hazards}
switch -- $mode {
    hazards   {set top tb_pipeline}
    full      {set top tb_processor}
    compare   {set top tb_comparison}
    predictor {set top tb_predictor}
    default   {error "Choose hazards, full, compare or predictor"}
}
catch {quit -sim}
if {![file isdirectory bonus_work]} {vlib bonus_work}
vmap bonus_work bonus_work
vlog -work bonus_work +define+PIPELINE {*}[glob *.v pipeline/*.v tests/*.v]
vsim -onfinish stop -voptargs=+acc bonus_work.$top
if {$mode eq "hazards"} {
    add wave sim:/tb_pipeline/clk sim:/tb_pipeline/reset
    foreach s {pc id_pc ex_pc mem_pc wb_pc} {
        add wave -radix unsigned sim:/tb_pipeline/dut/DP/$s
    }
    foreach s {id_valid ex_valid mem_valid wb_valid stall forward_a forward_b ex_guess taken redirect write_rd write_mem} {
        add wave sim:/tb_pipeline/dut/DP/$s
    }
} else {
    add wave sim:/$top/*
}
run -all
