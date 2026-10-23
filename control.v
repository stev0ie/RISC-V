module control(
    input [6:0] Opcode,
    input [3:0] funct3,
    input funct7,
    input zero,
    output [2:0] ALUControl,
    output PCSrc,
    output ResultSrc,
    output MemWrite,
    output ALUSrc,
    output [1:0] ImmSrc,
    output RegWrite
);


endmodule