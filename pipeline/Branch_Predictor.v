// 64 two-bit saturating counters indexed by word address.
// IF calculates the B target directly. Only resolved branches train the table.
module branch_predictor(
    input clk, reset,
    input [31:0] fetch_pc, inst, ex_pc,
    input train, taken,
    output predict_taken,
    output [31:0] predicted_pc
);
    reg [1:0] counters [0:63];
    integer i;
    wire [5:0] index = ex_pc[7:2];
    wire [31:0] offset;
    immediate_generator target_offset(inst, 3'b010, offset);
    assign predict_taken = inst[6:0] == 7'h63 && counters[fetch_pc[7:2]][1];
    assign predicted_pc = predict_taken ? fetch_pc + offset : fetch_pc + 4;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i=0; i<64; i=i+1) counters[i] <= 2'b01;
        end else if (train) begin
            if (taken && counters[index] != 3)
                counters[index] <= counters[index] + 2'd1;
            else if (!taken && counters[index] != 0)
                counters[index] <= counters[index] - 2'd1;
        end
    end
endmodule
