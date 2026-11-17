module imem#(
    parameter int MEM_SIZE = 64,
    parameter string FILE_NAME = "program.txt"
    )(
    input [31:0] A,
    output [31:0] RD
);

reg [31:0] mem[0:MEM_SIZE-1];  // MEM_SIZE words of 32 bits each

initial begin
    $readmemh(FILE_NAME, mem);  // read memory contents from file
end

assign RD = mem[A[31:2]];  // read data from memory at address A (word-aligned)



endmodule