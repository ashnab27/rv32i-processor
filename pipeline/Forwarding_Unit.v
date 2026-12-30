// Choose each register operand independently. A younger producer wins.
// A load in MEM has an address, not the loaded value. The interlock
// keeps any dependent instruction out of EX until the load reaches WB.
module forwarding_unit(
    input [4:0] rs1, rs2, mem_rd, wb_rd,
    input mem_write_rd, mem_load, wb_write_rd,
    output [1:0] forward_a, forward_b
);
    function [1:0] select_source;
        input [4:0] src, m, w;
        input m_we, load, w_we;
        begin
            if (src == 0) select_source = 0;
            else if (m_we && src == m) select_source = load ? 0 : 2;
            else if (w_we && src == w) select_source = 1;
            else select_source = 0;
        end
    endfunction
    assign forward_a = select_source(rs1,mem_rd,wb_rd,mem_write_rd,mem_load,wb_write_rd);
    assign forward_b = select_source(rs2,mem_rd,wb_rd,mem_write_rd,mem_load,wb_write_rd);
endmodule
