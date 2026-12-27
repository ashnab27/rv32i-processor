module Branch_comparator(input [31:0] A, input [31:0] B, input BrUn,
                         output BrEq, output BrLT);
assign BrEq = (A == B);
assign BrLT = (BrUn == 1'b0) ? ($signed(A) < $signed(B)) : (A < B);
endmodule
