module control(
    input [6:0] Opcode,
    input [2:0] funct3,
    input funct7,
    input zero,
    output [2:0] ALUControl,
    output PCSrc,
    output [1:0] ResultSrc,
    output MemWrite,
    output ALUSrc,
    output [1:0] ImmSrc,
    output RegWrite
);

wire [1:0] ALUOp;
wire Branch, Jump;

main_decoder main_decoder(
    .op(Opcode),
    .ResultSrc(ResultSrc),
    .MemWrite(MemWrite),
    .ALUSrc(ALUSrc),
    .ImmSrc(ImmSrc),
    .RegWrite(RegWrite),
    .ALUOp(ALUOp),
    .Branch(Branch),
    .Jump(Jump)
);

alu_decoder alu_decoder(
    .ALUOp(ALUOp),
    .funct3(funct3),
    .funct7(funct7),
    .op5(Opcode[5]),
    .ALUControl(ALUControl)
);

assign PCSrc = (Branch & zero) | Jump;


endmodule