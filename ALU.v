module ALU #(
    parameter WIDTH = 32
)(
    input      [WIDTH-1:0] A,
    input      [WIDTH-1:0] B,
    input      [2:0]       ALUControl,
    output     [WIDTH-1:0] ALUResult,
    output                 N, Z, C, V
);

wire [WIDTH-1:0] sum, bmux;
wire             cout, overflow;

assign bmux        = ALUControl[0] ? ~B : B;    // if sub, use ~B else use B
assign {cout, sum} = A + bmux + ALUControl[0];  // if sub, add 1 (two's complement)
assign overflow    = (A[WIDTH-1] ^ sum[WIDTH-1])
                   & ~(A[WIDTH-1] ^ B[WIDTH-1] ^ ALUControl[0]);
assign ALUResult = (ALUControl == 3'b000 || ALUControl == 3'b001) ? sum :     // add/sub
                  (ALUControl == 3'b010) ? (A & B) :                          // and
                  (ALUControl == 3'b011) ? (A | B) :                          // or
                  (ALUControl == 3'b101) ? {{(WIDTH-1){1'b0}}, sum[WIDTH-1] ^ overflow} : // slt (A-B < 0)
                  {WIDTH{1'b0}};

assign N = ALUResult[WIDTH-1];                                  // negative flag
assign Z = ~|ALUResult;                                         // zero flag
assign C = ~ALUControl[1] & cout;                               // carry flag (add/sub only)
assign V = ~ALUControl[1] & overflow;                           // overflow flag (add/sub only)

endmodule
