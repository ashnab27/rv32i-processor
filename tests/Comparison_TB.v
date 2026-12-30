`timescale 1ns/1ps
// Advance the original core once per valid pipeline retirement.
// A store commits in MEM, so remember its bus transaction for one cycle.
module tb_comparison;
    reg clk=0, ref_clk=0, reset=1;
    wire [31:0] pc, inst, alu, wb, ref_pc, ref_inst, ref_alu, ref_wb;
    pipeline_processor dut(clk,reset,pc,inst,alu,wb);
    processor_top baseline(ref_clk,reset,ref_pc,ref_inst,ref_alu,ref_wb);
    always #5 clk=~clk;
    integer count=0, cycles=0, i;
    reg store=0;
    reg [31:0] addr, data;
    reg [2:0] width_code;
    wire ref_write = baseline.RegWEn && ref_inst[11:7]!=0;
    initial begin
        #2 ref_clk=1;
        #2 ref_clk=0;
        @(negedge clk) reset=0;
        repeat (500) @(negedge clk);
        $display("FAIL comparison timeout");
        $finish;
    end
    always @(posedge clk) if (!reset) begin
        cycles=cycles+1;
        store <= dut.DP.write_mem;
        addr <= dut.DP.mem_result;
        data <= dut.DP.mem_data;
        width_code <= dut.DP.mem_f3;
        if (dut.DP.wb_valid) begin
            count=count+1;
            if (dut.DP.wb_pc !== ref_pc || dut.DP.write_rd !== ref_write ||
                (ref_write && (dut.DP.wb_rd !== ref_inst[11:7] || wb !== ref_wb)) ||
                store !== baseline.MemRW ||
                (store && (addr !== ref_alu || data !== baseline.DP.DataB ||
                           width_code !== ref_inst[14:12]))) begin
                $display("FAIL retirement %0d PC %h expected %h WB %h expected %h",
                         count,dut.DP.wb_pc,ref_pc,wb,ref_wb);
                $finish;
            end
            // Stop after the first terminal JAL x0,0 in the supplied image.
            if (ref_pc==524 && ref_inst==32'h0000006f) begin
                #1;
                for (i=0;i<1024;i=i+1)
                    if (dut.DP.DMEM.mem[i] !== baseline.DP.DMEM.mem[i]) begin
                        $display("FAIL memory word %0d",i);
                        $finish;
                    end
                $display("Matched %0d retirements in %0d cycles and all 1024 memory words",count,cycles);
                $display("COMPARISON PASSED");
                $finish;
            end
            #1 ref_clk=1;
            #1 ref_clk=0;
        end
    end
endmodule
