`timescale 1ns/1ps

module tb_control;
    reg  [6:0] Opcode;
    reg  [2:0] funct3;
    reg        funct7, zero;
    wire [2:0] ALUControl;
    wire [1:0] ImmSrc;
    wire       PCSrc, ResultSrc, MemWrite, ALUSrc, RegWrite;

    control dut (Opcode, funct3, funct7, zero, ALUControl, PCSrc,
                 ResultSrc, MemWrite, ALUSrc, ImmSrc, RegWrite);

    // golden model: {ALUControl, PCSrc, ResultSrc, MemWrite, ALUSrc, ImmSrc, RegWrite}
    // mask bit = 0 -> don't care
    reg [9:0] exp, mask;
    reg [2:0] r_alu;  // ALUControl for r-type

    integer i, errors = 0;

    initial begin
        for (i = 0; i < 10000; i = i + 1) begin
            // random valid instruction: lw / sw / r-type / beq
            case ($random & 3)
                0: Opcode = 7'b0000011;
                1: Opcode = 7'b0100011;
                2: Opcode = 7'b0110011;
                3: Opcode = 7'b1100011;
            endcase
            // funct3 of the supported r-type ops: add/sub, slt, or, and
            case ($random & 3)
                0: funct3 = 3'b000;
                1: funct3 = 3'b010;
                2: funct3 = 3'b110;
                3: funct3 = 3'b111;
            endcase
            {funct7, zero} = $random;
            #1;

            case (funct3[2:0])
                3'b000:  r_alu = ({Opcode[5], funct7} == 2'b11) ? 3'b001 : 3'b000;
                3'b010:  r_alu = 3'b101;
                3'b110:  r_alu = 3'b011;
                default: r_alu = 3'b010;
            endcase

            mask = 10'h3FF;
            case (Opcode)
                7'b0000011: exp = {3'b000, 1'b0,  1'b1, 1'b0, 1'b1, 2'b00, 1'b1};  // lw
                7'b0100011: begin                                                   // sw
                    exp = {3'b000, 1'b0,  1'bx, 1'b1, 1'b1, 2'b01, 1'b0};
                    mask[5] = 0;      // ResultSrc
                end
                7'b0110011: begin                                                   // r-type
                    exp = {r_alu,  1'b0,  1'b0, 1'b0, 1'b0, 2'bxx, 1'b1};
                    mask[2:1] = 0;    // ImmSrc
                end
                7'b1100011: begin                                                   // beq
                    exp = {3'b001, zero,  1'bx, 1'b0, 1'b0, 2'b10, 1'b0};
                    mask[5] = 0;      // ResultSrc
                end
            endcase

            if (((({ALUControl, PCSrc, ResultSrc, MemWrite, ALUSrc, ImmSrc, RegWrite}) ^ exp) & mask) !== 0) begin
                errors = errors + 1;
                $display("ERROR op=%b f3=%b f7=%b zero=%b got %b exp %b mask %b",
                         Opcode, funct3[2:0], funct7, zero,
                         {ALUControl, PCSrc, ResultSrc, MemWrite, ALUSrc, ImmSrc, RegWrite},
                         exp, mask);
            end
        end
        $display("%s: %0d errors", errors ? "FAILED" : "PASSED", errors);
        $finish;
    end
endmodule
