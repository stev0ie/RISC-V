module ALU #(
    parameter WIDTH = 32
)(
    input      [WIDTH-1:0] A,
    input      [WIDTH-1:0] B,
    input      [1:0]       ALUControl,
    output     [WIDTH-1:0] ALUResult,
    output                 N, Z, C, V
);

wire [WIDTH-1:0] sum, bmux;
wire             cout;

assign bmux        = ALUControl[0] ? ~B : B;    // if sub, use ~B else use B
assign {cout, sum} = A + bmux + ALUControl[0];  // if sub, add 1 (two's complement)
assign ALUResult = (ALUControl == 2'b00 || ALUControl == 2'b01) ? sum :
                  (ALUControl == 2'b10) ? (A & B) :
                  (A | B);  // add/sub/and/or

assign N = ALUResult[WIDTH-1];                                  // negative flag
assign Z = ~|ALUResult;                                         // zero flag
assign C = ~ALUControl[1] & cout;                               // carry flag (add/sub only)
assign V = ~ALUControl[1] & (A[WIDTH-1] ^ sum[WIDTH-1])
         & ~(A[WIDTH-1] ^ B[WIDTH-1] ^ ALUControl[0]);          // overflow flag (add/sub only)

endmodule
