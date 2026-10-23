module datapath #(
    parameter [31:0] RESET_PC = 32'h0
    )(
        input clk, 
        input reset,
        input RegWrite,
        input [2:0] ALUControl,
        input [31:0] Instr,
        output reg [31:0] PC,
        output [31:0] ALUResult,
        input [31:0] ReadData,
        input [1:0] ImmSrc,
        input MemWrite,
        input ALUSrc,
        input ResultSrc,
        input PCSrc
    );
reg [31:0] SrcA, ImmExt, WriteData;
wire [31:0] SrcB, Result, PCTarget, PCplus4, PCNext;
wire Z, C, N, V;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        PC <= RESET_PC;
    end else begin
        PC <= PCNext;
    end
end

assign PCplus4 = PC + 32'd4;

regfile register_file (
    .clk(clk),
    .WE3(RegWrite),
    .A1(Instr[19:15]), 
    .A2(Instr[24:20]), 
    .A3(Instr[11:7]),  
    .WD3(Result),
    .RD1(SrcA),
    .RD2(WriteData)
);

assign ImmExt = (ImmSrc == 2'b00) ? {{20{Instr[31]}}, Instr[31:25], Instr[11:7]}:
                (ImmSrc == 2'b01) : {{20{Instr[31]}}, Instr[31:20]} :
                (ImmSrc == 2'b10) : {{20{Instr[31]}}, Instr[7], Instr[30:25], Instr[11:8], 1’b0} // sign-extend immediate for sw or lw

assign PCTarget = PCplus4 + ImmExt; // calculate target address for branch
assign PCNext = (PCSrc) ? PCTarget : PCplus4; // select next PC value based on branch condition
assign SrcB = (ALUSrc) ? ImmExt : WriteData;

assign Result = (ResultSrc) ? ReadData : ALUResult;

ALU alu_1 (
    .A(SrcA),
    .B(ImmExt),
    .ALUControl(ALUControl),
    .ALUResult(ALUResult),
    .N(N),
    .Z(Z),
    .C(C),
    .V(V)
)

dmem data_memory (
    .clk(clk),
    .A(ALUResult),
    .WD(WriteData),
    .WE(MemWrite),
    .RD(ReadData)
);


endmodule