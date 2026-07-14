`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Ofek shpaizer and Ben steinmann
// 
// Create Date:     11/10/2018 08:59:38 PM
// Design Name:     EE3 lab1
// Module Name:     CSA
// Project Name:    Electrical Lab 3, FPGA Experiment #1
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions:   Vivado 2016.4
// Description:     Variable length binary adder. The parameter N determines
//                  the bit width of the operands. Implemented according to 
//                  Conditional Sum Adder.
// 
// Dependencies:    FA
// 
// Revision:        2.0
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module CSA(a, b, ci, sum, co);

    parameter N=4;
    parameter K = N >> 1;
    
    input [N-1:0] a;
    input [N-1:0] b;
    input ci;
    output [N-1:0] sum;
    output co;
    
    generate
        // Base Case: "CSA(1) being a full adder" 
        if (N == 1) begin
            FA fa_unit (
                .a(a), 
                .b(b), 
                .ci(ci), 
                .sum(sum), 
                .co(co)
            );
        end
        else begin
            // Recursive Step
            
            // Internal wires for the parts shown in the diagram
            wire c_lower;          // C[k] in diagram
            wire [N-1:K] sum0, sum1; // S0 and S1 in diagram
            wire co0, co1;         // C0 and C1

            // Lower k bits: "csa(k)" 
            // This generates the carry C[k] used for selection later
            CSA #(.N(K)) lower_part (
                .a(a[K-1:0]), 
                .b(b[K-1:0]), 
                .ci(ci), 
                .sum(sum[K-1:0]), 
                .co(c_lower)
            );

            // Higher n-k bits (Assumption: Carry=0)
            // Corresponds to "csa(n-k)" with '0' input 
            CSA #(.N(N-K)) upper_part_0 (
                .a(a[N-1:K]), 
                .b(b[N-1:K]), 
                .ci(1'b0),     // Fixed '0'
                .sum(sum0), 
                .co(co0)
            );

            //  Higher n-k bits (Assumption: Carry=1)
            // Corresponds to "csa(n-k)" with '1' input 
            CSA #(.N(N-K)) upper_part_1 (
                .a(a[N-1:K]), 
                .b(b[N-1:K]), 
                .ci(1'b1),     // Fixed '1'
                .sum(sum1), 
                .co(co1)
            );

            //  MUX Stage
            // Selecting based on c_lower (C[k])
            assign sum[N-1:K] = (c_lower) ? sum1 : sum0;
            assign co         = (c_lower) ? co1  : co0;
        end
    endgenerate

    
endmodule
