`timescale 1ns/1ps

module tb_ALU;
    reg  [31:0] A, B;
    reg  [1:0]  ALUControl;
    wire [31:0] ALUResult;
    wire        N, Z, C, V;

    ALU dut (A, B, ALUControl, ALUResult, N, Z, C, V);

    // golden model: compute in 33 bits
    reg [31:0] exp_r;
    reg        exp_c, exp_v;
    reg [32:0] u, s;  // zero-extended / sign-extended result

    integer i, errors = 0;

    initial begin
        for (i = 0; i < 10000; i = i + 1) begin
            {A, B, ALUControl} = {$random, $random, $random, $random, $random};
            #1;

            u = ALUControl[0] ? {1'b0, A} - B : {1'b0, A} + B;
            s = ALUControl[0] ? {A[31], A} - {B[31], B}
                              : {A[31], A} + {B[31], B};
            case (ALUControl)
                2'b10:   exp_r = A & B;
                2'b11:   exp_r = A | B;
                default: exp_r = u[31:0];
            endcase
            exp_c = ~ALUControl[1] & (u[32] ^ ALUControl[0]);  // sub: carry = NOT borrow
            exp_v = ~ALUControl[1] & (s[32] ^ s[31]);

            if ({ALUResult, N, Z, C, V} !== {exp_r, exp_r[31], exp_r == 0, exp_c, exp_v}) begin
                errors = errors + 1;
                $display("ERROR op=%b A=%h B=%h got R=%h NZCV=%b%b%b%b exp R=%h",
                         ALUControl, A, B, ALUResult, N, Z, C, V, exp_r);
            end
        end
        $display("%s: %0d errors", errors ? "FAILED" : "PASSED", errors);
        $finish;
    end
endmodule
