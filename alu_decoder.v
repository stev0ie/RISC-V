module alu_decoder(
input [1:0] ALUOp,
input [2:0] funct3,
input funct7,
input op5,
output reg [2:0] ALUControl
);

always @(*) begin
    case(ALUOp)
        2'b00: begin
            ALUControl = 3'b000; // add
        end
        2'b01: begin
            ALUControl = 3'b001; // sub
        end
        2'b10: begin
            case(funct3) 
                3'b000: begin
                    case({op5, funct7})
                        2'b00, 2'b01, 2'b10: ALUControl = 3'b000; // add
                        default:             ALUControl = 3'b001; // sub
                    endcase // {op5, funct7}
                end
                3'b010: ALUControl = 3'b101; // slt
                3'b110: ALUControl = 3'b011; // or
                3'b111: ALUControl = 3'b010; // and
                default: ALUControl = 3'b000; // add
            endcase //funct 3

        end

    endcase
end

endmodule