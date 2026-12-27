module pc_adder(input [31:0] pc, output [31:0] pc4);
assign pc4 = pc + 32'h00000004;
endmodule

module pc_mux(input [31:0] pc4, input [31:0] target, input PCSel, output [31:0] pc_next);
assign pc_next = PCSel ? target : pc4;
endmodule

module program_counter(input clk, input reset, input [31:0] next_pc, output reg [31:0] pc_out);
always @(posedge clk or posedge reset) begin
    if (reset)
        pc_out <= 32'h00000000;
    else
        pc_out <= next_pc;
end
endmodule
