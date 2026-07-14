`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Ofek shpaizer and Ben steinmann
// 
// Create Date:     05/05/2019 00:16 AM
// Design Name:     EE3 lab1
// Module Name:     Lim_Inc
// Project Name:    Electrical Lab 3, FPGA Experiment #1
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions:   Vivado 2016.4
// Description:     Incrementor modulo L, where the input a is *saturated* at L 
//                  If a+ci>L, then the output will be s=0,co=1 anyway.
// 
// Dependencies:    Compadder
// 
// Revision:        3.0
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module Lim_Inc(a, ci, sum, co);
    
    parameter L = 10;
    localparam N = $clog2(L);
    
    input [N-1:0] a;
    input ci;
    output [N-1:0] sum;
    output co;

   // Internal wires to hold the result from the Adder
    wire [N-1:0] raw_sum;
    wire raw_co;

    // Use CSA to calculate (a + 0 + ci)
    // We connect 'b' to zeros because we act as an incrementor
    CSA #(.N(N)) adder_unit (
        .a(a), 
        .b({N{1'b0}}), // Vector of N zeros
        .ci(ci), 
        .sum(raw_sum), 
        .co(raw_co)
    );

    // Check the limit condition (a+ci >= L)
    // If the full result ({raw_co, raw_sum}) is greater or equal to L:
    // Output: sum=0, co=1. Otherwise: sum=raw_sum, co=0.
    
    wire limit_reached;
    assign limit_reached = ({raw_co, raw_sum} >= L);

    assign sum = (limit_reached) ? {N{1'b0}} : raw_sum;
    assign co  = (limit_reached) ? 1'b1      : 1'b0;
endmodule
