`timescale 1ns/1ps
module tb_processor;

reg clk;
reg reset;

wire [31:0] pc;
wire [31:0] inst;
wire [31:0] alu_result;
wire [31:0] wb;

`ifdef PIPELINE
pipeline_processor DUT(clk, reset, pc, inst, alu_result, wb);
`else
processor_top DUT(clk, reset, pc, inst, alu_result, wb);
`endif

always #5 clk = ~clk;

integer errors;

initial begin
    clk = 0;
    reset = 1;
    errors = 0;

    #6;
    reset = 0;

    #2000;

    if (DUT.DP.RF.q0 == 32'h00000000)
        $display("Pass, x0");
    else begin
        $display("Fail, x0 = %h, expected 00000000", DUT.DP.RF.q0);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg1.Q == 32'h80000001)
        $display("Pass, x1");
    else begin
        $display("Fail, x1 = %h, expected 80000001", DUT.DP.RF.reg1.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg2.Q == 32'h0000000C)
        $display("Pass, x2");
    else begin
        $display("Fail, x2 = %h, expected 0000000C", DUT.DP.RF.reg2.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg3.Q == 32'hFFFFFFFF)
        $display("Pass, x3");
    else begin
        $display("Fail, x3 = %h, expected FFFFFFFF", DUT.DP.RF.reg3.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg4.Q == 32'h0F0F0F0F)
        $display("Pass, x4");
    else begin
        $display("Fail, x4 = %h, expected 0F0F0F0F", DUT.DP.RF.reg4.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg5.Q == 32'h0F0F0F0F)
        $display("Pass, x5");
    else begin
        $display("Fail, x5 = %h, expected 0F0F0F0F", DUT.DP.RF.reg5.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg6.Q == 32'hFFFFFF0C)
        $display("Pass, x6");
    else begin
        $display("Fail, x6 = %h, expected FFFFFF0C", DUT.DP.RF.reg6.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg7.Q == 32'h0000FF0C)
        $display("Pass, x7");
    else begin
        $display("Fail, x7 = %h, expected 0000FF0C", DUT.DP.RF.reg7.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg8.Q == 32'hFFFFFFFF)
        $display("Pass, x8");
    else begin
        $display("Fail, x8 = %h, expected FFFFFFFF", DUT.DP.RF.reg8.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg9.Q == 32'h000000FF)
        $display("Pass, x9");
    else begin
        $display("Fail, x9 = %h, expected 000000FF", DUT.DP.RF.reg9.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg10.Q == 32'h0000000C)
        $display("Pass, x10");
    else begin
        $display("Fail, x10 = %h, expected 0000000C", DUT.DP.RF.reg10.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg11.Q == 32'h00000001)
        $display("Pass, x11");
    else begin
        $display("Fail, x11 = %h, expected 00000001", DUT.DP.RF.reg11.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg12.Q == 32'h00005000)
        $display("Pass, x12");
    else begin
        $display("Fail, x12 = %h, expected 00005000", DUT.DP.RF.reg12.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg13.Q == 32'h0E000F01)
        $display("Pass, x13");
    else begin
        $display("Fail, x13 = %h, expected 0E000F01", DUT.DP.RF.reg13.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg14.Q == 32'h5000FFFF)
        $display("Pass, x14");
    else begin
        $display("Fail, x14 = %h, expected 5000FFFF", DUT.DP.RF.reg14.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg15.Q == 32'h0000000E)
        $display("Pass, x15");
    else begin
        $display("Fail, x15 = %h, expected 0000000E", DUT.DP.RF.reg15.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg16.Q == 32'hFFFFFFFF)
        $display("Pass, x16");
    else begin
        $display("Fail, x16 = %h, expected FFFFFFFF", DUT.DP.RF.reg16.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg17.Q == 32'hFFFFFFFB)
        $display("Pass, x17");
    else begin
        $display("Fail, x17 = %h, expected FFFFFFFB", DUT.DP.RF.reg17.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg18.Q == 32'h00000007)
        $display("Pass, x18");
    else begin
        $display("Fail, x18 = %h, expected 00000007", DUT.DP.RF.reg18.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg19.Q == 32'h00000007)
        $display("Pass, x19");
    else begin
        $display("Fail, x19 = %h, expected 00000007", DUT.DP.RF.reg19.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg20.Q == 32'h000001BC)
        $display("Pass, x20");
    else begin
        $display("Fail, x20 = %h, expected 000001BC", DUT.DP.RF.reg20.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg21.Q == 32'h000001C8)
        $display("Pass, x21");
    else begin
        $display("Fail, x21 = %h, expected 000001C8", DUT.DP.RF.reg21.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg22.Q == 32'h000001E9)
        $display("Pass, x22");
    else begin
        $display("Fail, x22 = %h, expected 000001E9", DUT.DP.RF.reg22.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg23.Q == 32'h000001E4)
        $display("Pass, x23");
    else begin
        $display("Fail, x23 = %h, expected 000001E4", DUT.DP.RF.reg23.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg24.Q == 32'h12345000)
        $display("Pass, x24");
    else begin
        $display("Fail, x24 = %h, expected 12345000", DUT.DP.RF.reg24.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg25.Q == 32'h00002068)
        $display("Pass, x25");
    else begin
        $display("Fail, x25 = %h, expected 00002068", DUT.DP.RF.reg25.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg26.Q == 32'h00000280)
        $display("Pass, x26");
    else begin
        $display("Fail, x26 = %h, expected 00000280", DUT.DP.RF.reg26.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg27.Q == 32'h00000500)
        $display("Pass, x27");
    else begin
        $display("Fail, x27 = %h, expected 00000500", DUT.DP.RF.reg27.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg28.Q == 32'h0000000F)
        $display("Pass, x28");
    else begin
        $display("Fail, x28 = %h, expected 0000000F", DUT.DP.RF.reg28.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg29.Q == 32'h00000000)
        $display("Pass, x29");
    else begin
        $display("Fail, x29 = %h, expected 00000000", DUT.DP.RF.reg29.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg30.Q == 32'h00000032)
        $display("Pass, x30");
    else begin
        $display("Fail, x30 = %h, expected 00000032", DUT.DP.RF.reg30.Q);
        errors = errors + 1;
    end

    if (DUT.DP.RF.reg31.Q == 32'h000002AA)
        $display("Pass, x31");
    else begin
        $display("Fail, x31 = %h, expected 000002AA", DUT.DP.RF.reg31.Q);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[160] == 32'h8000000D)
        $display("Pass, MEM[280]");
    else begin
        $display("Fail, MEM[280] = %h, expected 8000000D", DUT.DP.DMEM.mem[160]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[161] == 32'h8000000B)
        $display("Pass, MEM[284]");
    else begin
        $display("Fail, MEM[284] = %h, expected 8000000B", DUT.DP.DMEM.mem[161]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[162] == 32'hF0F0F000)
        $display("Pass, MEM[288]");
    else begin
        $display("Fail, MEM[288] = %h, expected F0F0F000", DUT.DP.DMEM.mem[162]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[163] == 32'h00000001)
        $display("Pass, MEM[28C]");
    else begin
        $display("Fail, MEM[28C] = %h, expected 00000001", DUT.DP.DMEM.mem[163]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[164] == 32'h00000000)
        $display("Pass, MEM[290]");
    else begin
        $display("Fail, MEM[290] = %h, expected 00000000", DUT.DP.DMEM.mem[164]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[165] == 32'h8F0F0F0E)
        $display("Pass, MEM[294]");
    else begin
        $display("Fail, MEM[294] = %h, expected 8F0F0F0E", DUT.DP.DMEM.mem[165]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[166] == 32'h00080000)
        $display("Pass, MEM[298]");
    else begin
        $display("Fail, MEM[298] = %h, expected 00080000", DUT.DP.DMEM.mem[166]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[167] == 32'hFFF80000)
        $display("Pass, MEM[29C]");
    else begin
        $display("Fail, MEM[29C] = %h, expected FFF80000", DUT.DP.DMEM.mem[167]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[168] == 32'h8F0F0F0F)
        $display("Pass, MEM[2A0]");
    else begin
        $display("Fail, MEM[2A0] = %h, expected 8F0F0F0F", DUT.DP.DMEM.mem[168]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[169] == 32'h00000001)
        $display("Pass, MEM[2A4]");
    else begin
        $display("Fail, MEM[2A4] = %h, expected 00000001", DUT.DP.DMEM.mem[169]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[170] == 32'h0F0F0EFF)
        $display("Pass, MEM[2A8]");
    else begin
        $display("Fail, MEM[2A8] = %h, expected 0F0F0EFF", DUT.DP.DMEM.mem[170]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[171] == 32'h00000001)
        $display("Pass, MEM[2AC]");
    else begin
        $display("Fail, MEM[2AC] = %h, expected 00000001", DUT.DP.DMEM.mem[171]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[172] == 32'h00000001)
        $display("Pass, MEM[2B0]");
    else begin
        $display("Fail, MEM[2B0] = %h, expected 00000001", DUT.DP.DMEM.mem[172]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[173] == 32'hF0F0F0F0)
        $display("Pass, MEM[2B4]");
    else begin
        $display("Fail, MEM[2B4] = %h, expected F0F0F0F0", DUT.DP.DMEM.mem[173]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[174] == 32'h000007FC)
        $display("Pass, MEM[2B8]");
    else begin
        $display("Fail, MEM[2B8] = %h, expected 000007FC", DUT.DP.DMEM.mem[174]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[175] == 32'h0000000C)
        $display("Pass, MEM[2BC]");
    else begin
        $display("Fail, MEM[2BC] = %h, expected 0000000C", DUT.DP.DMEM.mem[175]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[176] == 32'h80000000)
        $display("Pass, MEM[2C0]");
    else begin
        $display("Fail, MEM[2C0] = %h, expected 80000000", DUT.DP.DMEM.mem[176]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[177] == 32'h00000001)
        $display("Pass, MEM[2C4]");
    else begin
        $display("Fail, MEM[2C4] = %h, expected 00000001", DUT.DP.DMEM.mem[177]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[178] == 32'hFFFFFFFF)
        $display("Pass, MEM[2C8]");
    else begin
        $display("Fail, MEM[2C8] = %h, expected FFFFFFFF", DUT.DP.DMEM.mem[178]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[179] == 32'h12345000)
        $display("Pass, MEM[2CC]");
    else begin
        $display("Fail, MEM[2CC] = %h, expected 12345000", DUT.DP.DMEM.mem[179]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[180] == 32'h00002068)
        $display("Pass, MEM[2D0]");
    else begin
        $display("Fail, MEM[2D0] = %h, expected 00002068", DUT.DP.DMEM.mem[180]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[192] == 32'h00000000)
        $display("Pass, MEM[300]");
    else begin
        $display("Fail, MEM[300] = %h, expected 00000000", DUT.DP.DMEM.mem[192]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[320] == 32'h0F0F0F0F)
        $display("Pass, MEM[500]");
    else begin
        $display("Fail, MEM[500] = %h, expected 0F0F0F0F", DUT.DP.DMEM.mem[320]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[321] == 32'h0001FF0C)
        $display("Pass, MEM[504]");
    else begin
        $display("Fail, MEM[504] = %h, expected 0001FF0C", DUT.DP.DMEM.mem[321]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[322] == 32'h5000FFFF)
        $display("Pass, MEM[508]");
    else begin
        $display("Fail, MEM[508] = %h, expected 5000FFFF", DUT.DP.DMEM.mem[322]);
        errors = errors + 1;
    end

    if (DUT.DP.DMEM.mem[323] == 32'h0E000F01)
        $display("Pass, MEM[50C]");
    else begin
        $display("Fail, MEM[50C] = %h, expected 0E000F01", DUT.DP.DMEM.mem[323]);
        errors = errors + 1;
    end

    if (errors == 0)
        $display("ALL TESTS PASSED");
    else
        $display("%0d TESTS FAILED", errors);

    $stop;
end

endmodule
