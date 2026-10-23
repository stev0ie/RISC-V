module dmem #(
    parameter int MEM_SIZE = 256
)(
    input clk,
    input [31:0] A,
    input [31:0] WD,
    input WE,
    output [31:0] RD
);

reg [31:0] mem[0:MEM_SIZE-1];  // MEM_SIZE words of 32 bits each


assign RD = mem[A[31:2]];  // read data from memory at address A (word-aligned)

always @(posedge clk) begin
    if (WE) begin
        mem[A[31:2]] <= WD; 
    end
end
endmodule