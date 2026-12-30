// Same four debug outputs as processor_top. They refer to different stages.
module pipeline_processor(
    input clk, reset,
    output [31:0] pc, inst, alu_result, wb
);
    pipeline_datapath DP(clk, reset, pc, inst, alu_result, wb);
endmodule

module pipeline_datapath(
    input clk, reset,
    output [31:0] pc, inst, alu_result, wb
);
    // Stage registers. Valid bits qualify every architectural side effect.
    reg id_valid, ex_valid, mem_valid, wb_valid;
    reg [31:0] id_pc, id_inst, id_prediction;
    reg id_guess;
    reg [31:0] ex_pc, ex_prediction, ex_a, ex_b, ex_imm;
    reg ex_guess, ex_branch, ex_jump, ex_asel, ex_bsel, ex_we, ex_store;
    reg [4:0] ex_rs1, ex_rs2, ex_rd;
    reg [2:0] ex_f3;
    reg [3:0] ex_op;
    reg [1:0] ex_sel;

    reg [31:0] mem_pc, mem_result, mem_data;
    reg [4:0] mem_rd;
    reg [2:0] mem_f3;
    reg [1:0] mem_sel;
    reg mem_we, mem_store;
    reg [31:0] wb_pc, wb_result, wb_load;
    reg [4:0] wb_rd;
    reg [1:0] wb_sel;
    reg wb_we;

    // IF. A correction takes priority over holding the front end.
    wire stall, redirect, taken, predict_taken;
    wire [31:0] predicted_pc, actual_pc;
    wire [31:0] next_pc = redirect ? actual_pc : stall ? pc : predicted_pc;
    program_counter PC(clk, reset, next_pc, pc);
    instruction_memory IMEM(pc, inst);
    branch_predictor BPU(clk,reset,pc,inst,ex_pc,ex_valid && ex_branch,
                         taken,predict_taken,predicted_pc);

    // ID. WB bypass handles a write and a read on the same rising edge.
    wire [4:0] rs1 = id_inst[19:15], rs2 = id_inst[24:20];
    wire [31:0] raw_a, raw_b, imm;
    wire write_rd = wb_valid && wb_we && wb_rd != 0 && !reset;
    register_file_32x32 RF(clk,reset,rs1,raw_a,rs2,raw_b,wb_rd,wb,write_rd);
    wire [31:0] read_a = write_rd && rs1 == wb_rd ? wb : raw_a;
    wire [31:0] read_b = write_rd && rs2 == wb_rd ? wb : raw_b;
    wire [2:0] imm_sel;
    wire [1:0] alu_type, id_sel;
    wire [3:0] id_op;
    wire id_we, id_asel, id_bsel, id_store, id_branch, id_jump;
    main_decoder MD(id_inst[6:0],imm_sel,id_we,id_asel,id_bsel,id_store,
                    id_sel,id_branch,id_jump,alu_type);
    alu_decoder AD(alu_type,id_inst[14:12],id_inst[30],id_op);
    immediate_generator IG(id_inst,imm_sel,imm);
    hazard_detection_unit HDU(id_inst,id_valid,ex_valid && ex_we && ex_sel == 0,
                              ex_rd,stall);

    // EX. Forward before selecting PC or immediate so stores and comparisons
    // also receive fresh register values.
    wire [1:0] forward_a, forward_b;
    forwarding_unit FU(ex_rs1,ex_rs2,mem_rd,wb_rd,mem_valid && mem_we,
                       mem_sel == 0,write_rd,forward_a,forward_b);
    wire [31:0] mem_value = mem_sel == 2 ? mem_pc + 4 : mem_result;
    wire [31:0] a = forward_a == 2 ? mem_value : forward_a == 1 ? wb : ex_a;
    wire [31:0] b = forward_b == 2 ? mem_value : forward_b == 1 ? wb : ex_b;
    wire [31:0] alu_a, alu_b;
    wire br_unsigned, eq, lt, zero;
    alu_mux_a MA(a,ex_pc,ex_asel,alu_a);
    alu_mux_b MB(b,ex_imm,ex_bsel,alu_b);
    ALU_32bit ALU(alu_a,alu_b,ex_op,alu_result,zero);
    Branch_comparator CMP(a,b,br_unsigned,eq,lt);
    branch_logic BL(ex_branch,ex_jump,ex_f3,eq,lt,taken,br_unsigned);
    assign actual_pc = taken ? {alu_result[31:1],1'b0} : ex_pc + 4;
    assign redirect = ex_valid && (ex_branch || ex_jump) && actual_pc != ex_prediction;

    // MEM and WB. The register destination travels with the result.
    wire [31:0] load_data;
    wire write_mem = mem_valid && mem_store && !reset;
    data_memory DMEM(clk,write_mem,mem_f3,mem_result,mem_data,load_data);
    writeback_mux WB(wb_load,wb_result,wb_pc + 32'd4,wb_sel,wb);

    // Only validity needs resetting. Ignore data in empty slots.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            id_valid <= 0;
            ex_valid <= 0;
            mem_valid <= 0;
            wb_valid <= 0;
        end else begin
            // IF/ID holds on a load dependency. A redirect kills both younger slots.
            if (redirect) id_valid <= 0;
            else if (!stall) begin
                id_valid <= 1;
                id_pc <= pc;
                id_inst <= inst;
                id_prediction <= predicted_pc;
                id_guess <= predict_taken;
            end

            // ID/EX inserts an invalid slot while the older load continues.
            ex_valid <= id_valid && !stall && !redirect;
            ex_pc <= id_pc;
            ex_prediction <= id_prediction;
            ex_guess <= id_guess;
            ex_a <= read_a;
            ex_b <= read_b;
            ex_rs1 <= rs1;
            ex_rs2 <= rs2;
            ex_rd <= id_inst[11:7];
            ex_f3 <= id_inst[14:12];
            ex_imm <= imm;
            ex_op <= id_op;
            ex_asel <= id_asel;
            ex_bsel <= id_bsel;
            ex_branch <= id_branch;
            ex_jump <= id_jump;
            ex_we <= id_we;
            ex_sel <= id_sel;
            ex_store <= id_store;

            // EX/MEM
            mem_valid <= ex_valid;
            mem_pc <= ex_pc;
            mem_result <= alu_result;
            mem_data <= b;
            mem_f3 <= ex_f3;
            mem_rd <= ex_rd;
            mem_sel <= ex_sel;
            mem_store <= ex_store;
            mem_we <= ex_we;

            // MEM/WB
            wb_valid <= mem_valid;
            wb_pc <= mem_pc;
            wb_rd <= mem_rd;
            wb_sel <= mem_sel;
            wb_we <= mem_we;
            wb_result <= mem_result;
            wb_load <= load_data;
        end
    end
endmodule
