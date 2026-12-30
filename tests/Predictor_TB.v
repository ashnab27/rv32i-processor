`timescale 1ns/1ps
module tb_predictor;
    reg clk=0, reset=1, train=0, taken=0;
    reg [31:0] pc=52, inst=32'hfe049ee3;
    wire guess;
    wire [31:0] next_pc;
    branch_predictor dut(clk,reset,pc,inst,32'd52,train,taken,guess,next_pc);
    always #5 clk=~clk;
    task step;
        input outcome;
        input [1:0] expected;
        begin
            train=1;
            taken=outcome;
            @(negedge clk);
            if (dut.counters[13]!==expected || guess!==expected[1] ||
                next_pc!==(expected[1] ? 32'd48 : 32'd56)) begin
                $display("FAIL counter or next PC at state %b",expected);
                $finish;
            end
        end
    endtask
    initial begin
        @(negedge clk) reset=0;
        step(0,0);
        step(0,0);
        step(1,1);
        step(1,2);
        step(1,3);
        step(1,3);
        step(0,2);
        train=0;
        pc=56;
        @(negedge clk);
        if (guess!==0 || next_pc!==60 || dut.counters[13]!==2) begin
            $display("FAIL index isolation or disabled training");
            $finish;
        end
        pc=52;
        inst=32'h00000013;
        @(negedge clk);
        if (guess!==0 || next_pc!==56) begin
            $display("FAIL prediction for non-branch");
            $finish;
        end
        reset=1;
        @(negedge clk);
        if (dut.counters[13]!==1) begin
            $display("FAIL reset");
            $finish;
        end
        $display("PREDICTOR TEST PASSED");
        $finish;
    end
endmodule
