module datapath #(
    parameter [31:0] RESET_PC = 32'h0,
    parameter IMEM_FILE = "program.txt"
    )(
        input clk,
        input reset,
        output [31:0] WriteData,
        output [31:0] DataAdr,
        output MemWrite
    );
reg  [31:0] PC;
wire [31:0] Instr, ALUResult, SrcA, ReadData;
wire [31:0] SrcB, Result, PCTarget, PCplus4, PCNext, ImmExt;
wire Z, C, N, V;

// control unit outputs
wire RegWrite, ALUSrc, PCSrc;
wire [1:0] ResultSrc;
wire [1:0] ImmSrc;
wire [2:0] ALUControl;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        PC <= RESET_PC;
    end else begin
        PC <= PCNext;
    end
end

assign PCplus4 = PC + 32'd4;

imem #(
    .FILE_NAME(IMEM_FILE)
) instr_memory (
    .A(PC),
    .RD(Instr)
);

control control_unit (
    .Opcode(Instr[6:0]),
    .funct3(Instr[14:12]),
    .funct7(Instr[30]),
    .zero(Z),
    .ALUControl(ALUControl),
    .PCSrc(PCSrc),
    .ResultSrc(ResultSrc),
    .MemWrite(MemWrite),
    .ALUSrc(ALUSrc),
    .ImmSrc(ImmSrc),
    .RegWrite(RegWrite)
);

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

assign ImmExt = (ImmSrc == 2'b00) ? {{20{Instr[31]}}, Instr[31:20]} :
                (ImmSrc == 2'b01) ?  {{20{Instr[31]}}, Instr[31:25], Instr[11:7]} :
                (ImmSrc == 2'b10) ? {{20{Instr[31]}}, Instr[7], Instr[30:25], Instr[11:8], 1'b0} : // sign-extend immediate for sw or lw
                                    {{12{Instr[31]}}, Instr[19:12], Instr[20], Instr[30:21], 1'b0};

assign PCTarget = PC + ImmExt; // calculate target address for branch
assign PCNext = (PCSrc) ? PCTarget : PCplus4; // select next PC value based on branch condition
assign SrcB = (ALUSrc) ? ImmExt : WriteData;

assign Result = (ResultSrc == 2'b00) ? ALUResult :
                (ResultSrc == 2'b01) ? ReadData :
                (ResultSrc == 2'b10) ? PCplus4 : // for jalr
                32'b0; // default case

ALU alu_1 (
    .A(SrcA),
    .B(SrcB),
    .ALUControl(ALUControl),
    .ALUResult(ALUResult),
    .N(N),
    .Z(Z),
    .C(C),
    .V(V)
);

dmem data_memory (
    .clk(clk),
    .A(ALUResult),
    .WD(WriteData),
    .WE(MemWrite),
    .RD(ReadData)
);

assign DataAdr = ALUResult;


endmodule