// Only compare fields that the instruction actually reads. For example,
// ADDI bits 24:20 belong to its immediate, even if they match a load rd.
module hazard_detection_unit(
    input [31:0] id_inst,
    input id_valid, ex_load,
    input [4:0] ex_rd,
    output stall
);
    wire [6:0] op = id_inst[6:0];
    wire uses_b = op == 7'h33 || op == 7'h23 || op == 7'h63;
    wire uses_a = uses_b || op == 7'h13 || op == 7'h03 || op == 7'h67;
    assign stall = id_valid && ex_load && ex_rd != 0 &&
        ((uses_a && id_inst[19:15] == ex_rd) ||
         (uses_b && id_inst[24:20] == ex_rd));
endmodule
