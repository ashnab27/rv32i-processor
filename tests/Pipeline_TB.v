`timescale 1ns/1ps
// Small, hand-encoded program. Check cycle-level events as well as final state.
module tb_pipeline;
    reg clk = 0, reset = 1;
    wire [31:0] pc, inst, alu_result, wb;
    pipeline_processor dut(clk,reset,pc,inst,alu_result,wb);
    always #5 clk = ~clk;
    integer errors=0, cycles=0, retired=0, stalls=0, branches=0, hits=0;
    integer redirects=0, stores=0, combined=0, priority_seen=0, overlap=0;
    reg previous_stall=0, previous_redirect=0;
    reg [31:0] held_pc, held_inst, corrected_pc;
    task check;
        input ok;
        input [8*72-1:0] label_text;
        begin
            if (ok !== 1'b1) begin
                errors=errors+1;
                $display("FAIL cycle %0d %0s",cycles,label_text);
            end
        end
    endtask

    initial begin
        if ($test$plusargs("waves")) begin
            $dumpfile("results/pipeline.vcd");
            $dumpvars(0,tb_pipeline);
        end
        #1; // Allow the original instruction-memory initialization to finish.
        dut.DP.IMEM.memory[0]  = 32'h00500093; // addi x1,x0,5
        dut.DP.IMEM.memory[1]  = 32'h00208113; // addi x2,x1,2
        dut.DP.IMEM.memory[2]  = 32'h002081b3; // add x3,x1,x2  (WB and MEM)
        dut.DP.IMEM.memory[3]  = 32'h00118213; // addi x4,x3,1
        dut.DP.IMEM.memory[4]  = 32'h00220213; // addi x4,x4,2
        dut.DP.IMEM.memory[5]  = 32'h00402023; // sw x4,0(x0)   (newest wins)
        dut.DP.IMEM.memory[6]  = 32'h00002283; // lw x5,0(x0)
        dut.DP.IMEM.memory[7]  = 32'h00528333; // add x6,x5,x5  (stall)
        dut.DP.IMEM.memory[8]  = 32'h00002383; // lw x7,0(x0)
        dut.DP.IMEM.memory[9]  = 32'h00700413; // addi x8,x0,7  (no false stall)
        dut.DP.IMEM.memory[10] = 32'h00002003; // lw x0,0(x0)
        dut.DP.IMEM.memory[11] = 32'h00400493; // addi x9,x0,4
        dut.DP.IMEM.memory[12] = 32'hfff48493; // addi x9,x9,-1
        dut.DP.IMEM.memory[13] = 32'hfe049ee3; // bne x9,x0,-4  (T,T,T,N)
        dut.DP.IMEM.memory[14] = 32'h0080056f; // jal x10,+8
        dut.DP.IMEM.memory[15] = 32'h00602223; // wrong-path sw x6,4(x0)
        dut.DP.IMEM.memory[16] = 32'h01550593; // addi x11,x10,21 -> 81
        dut.DP.IMEM.memory[17] = 32'h00058667; // jalr x12,0(x11) -> 80
        dut.DP.IMEM.memory[18] = 32'h00100693; // wrong-path addi x13,x0,1
        dut.DP.IMEM.memory[19] = 32'h00602223; // wrong-path sw x6,4(x0)
        dut.DP.IMEM.memory[20] = 32'h00002703; // lw x14,0(x0)
        dut.DP.IMEM.memory[21] = 32'h00e02423; // sw x14,8(x0) (stall)
        dut.DP.IMEM.memory[22] = 32'h00002783; // lw x15,0(x0)
        dut.DP.IMEM.memory[23] = 32'h00e78663; // beq x15,x14,+12 (stall)
        dut.DP.IMEM.memory[24] = 32'h00602223; // wrong-path store
        dut.DP.IMEM.memory[25] = 32'h00200693; // wrong-path register write
        dut.DP.IMEM.memory[26] = 32'h00100813; // addi x16,x0,1 (completion)
        dut.DP.IMEM.memory[27] = 32'h00000013; // NOP during drain
        dut.DP.IMEM.memory[28] = 32'h00000013;
        dut.DP.IMEM.memory[29] = 32'h00000013;
        dut.DP.IMEM.memory[30] = 32'h00000013;
        @(negedge clk) reset=0;
        repeat(100) @(negedge clk);
        $display("FAIL timeout");
        $finish;
    end

    always @(posedge clk) if (!reset) begin
        cycles=cycles+1;
        if (previous_stall)
            check(pc===held_pc && dut.DP.id_inst===held_inst && !dut.DP.ex_valid,
                  "stall must hold fetch/decode and inject one bubble");
        if (previous_redirect)
            check(pc===corrected_pc && !dut.DP.ex_valid && !dut.DP.id_valid,
                  "redirect must flush both younger slots");
        previous_stall=dut.DP.stall;
        previous_redirect=dut.DP.redirect;
        held_pc=pc;
        held_inst=dut.DP.id_inst;
        corrected_pc=dut.DP.actual_pc;
        if (dut.DP.id_valid && dut.DP.ex_valid && dut.DP.mem_valid && dut.DP.wb_valid)
            overlap=overlap+1;
        if (dut.DP.stall) begin
            stalls=stalls+1;
            check(dut.DP.ex_pc==24 || dut.DP.ex_pc==80 || dut.DP.ex_pc==88,
                  "unexpected stall");
            $display("Cycle %0d  load-use stall at EX PC %0d",cycles,dut.DP.ex_pc);
        end
        if (dut.DP.ex_valid && dut.DP.ex_pc==8) begin
            combined=combined+1;
            check(dut.DP.forward_a==1 && dut.DP.forward_b==2,"WB/MEM dual forwarding");
        end
        if (dut.DP.ex_valid && dut.DP.ex_pc==20) begin
            priority_seen=priority_seen+1;
            check(dut.DP.forward_b==2 && dut.DP.b==15,"newest store operand wins");
        end
        if (dut.DP.redirect) redirects=redirects+1;
        if (dut.DP.ex_valid && dut.DP.ex_branch) begin
            branches=branches+1;
            if (dut.DP.ex_guess==dut.DP.taken) hits=hits+1;
            $display("Cycle %0d  branch PC %0d  predicted=%b actual=%b",cycles,
                     dut.DP.ex_pc,dut.DP.ex_guess,dut.DP.taken);
        end
        if (dut.DP.write_mem) begin
            stores=stores+1;
            check(dut.DP.mem_result==0 || dut.DP.mem_result==8,"wrong-path store");
        end
        if (dut.DP.wb_valid) begin
            retired=retired+1;
            if (dut.DP.wb_pc==104) begin
                @(negedge clk);
                check(overlap>0 && combined==1 && priority_seen==1,"stage overlap and bypass events");
                check(retired==28 && cycles==45 && redirects==5,"cycle accounting");
                check(stalls==3 && stores==2,"exact stall and store counts");
                check(branches==5 && hits==2,"loop predictor behavior");
                check(dut.DP.BPU.counters[13]==2,"saturate taken then decrement on exit");
                check(dut.DP.RF.q0==0 && dut.DP.RF.q6==30 && dut.DP.RF.q8==7,"load-use and x0");
                check(dut.DP.RF.q9==0 && dut.DP.RF.q10==60 && dut.DP.RF.q11==81 &&
                      dut.DP.RF.q12==72 && dut.DP.RF.q13==0 && dut.DP.RF.q16==1,
                      "loop, links, JALR alignment and flushed writes");
                check(dut.DP.DMEM.mem[0]==15 && dut.DP.DMEM.mem[1]==0 &&
                      dut.DP.DMEM.mem[2]==15,"store data and wrong-path suppression");
                $display("Cycles=%0d retired=%0d stalls=%0d branches=%0d hits=%0d redirects=%0d",
                         cycles,retired,stalls,branches,hits,redirects);
                if (errors==0) $display("PIPELINE TEST PASSED");
                else $display("FAIL %0d errors",errors);
                $finish;
            end
        end
    end
endmodule
