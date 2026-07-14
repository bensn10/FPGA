`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Ofek shpaizer and Ben steinmann
// 
// Create Date:     05/05/2019 00:16 AM
// Design Name:     EE3 lab1
// Module Name:     Lim_Inc_tb
// Project Name:    Electrical Lab 3, FPGA Experiment #1
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool Versions:   Vivado 2016.4
// Description:     Limited incrementor test bench
// 
// Dependencies:    Lim_Inc
// 
// Revision:        3.0
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module Lim_Inc_tb();

    reg [3:0] a; 
    reg ci, correct, loop_was_skipped;
    wire [3:0] sum;
    wire co;
    
    integer ai,cii;
    
    // Instantiate the UUT (Unit Under Test)
    
	// L=11 implies N=4 bits ($clog2(11)=4).
    // So we connect all 4 bits [3:0].
    Lim_Inc #(.L(11)) uut (
        .a(a),     
        .ci(ci),
        .sum(sum), 
        .co(co)
    );
    
    initial begin
        correct = 1;
        loop_was_skipped = 1;
        #1
        // Loop over carry-in (0 and 1)
        for (cii = 0; cii <= 1; cii = cii + 1) begin
            ci = cii;
            
            // Loop over input 'a' (0 to 15)
            for (ai = 0; ai < 16; ai = ai + 1) begin
                a = ai;
                
                #10; // Wait for result
                
                // Verification Logic for L=11
                // Check if (a + ci) reached or exceeded the limit 11
                if ( (ai + cii) >= 11 ) begin
                    // Case 1: Saturation (>= 11) -> Expect sum=0, co=1
                    if (sum !== 4'b0000 || co !== 1'b1) begin
                        correct = 0;
                        $display("Error at a=%d, ci=%d. Expected sum=0, co=1. Got sum=%d, co=%d", 
                                 ai, cii, sum, co);
                    end
                end 
                else begin
                    // Case 2: Normal operation (< 11) -> Expect a+ci
                    if (sum !== (ai + cii) || co !== 1'b0) begin
                        correct = 0;
                        $display("Error at a=%d, ci=%d. Expected sum=%d, co=0. Got sum=%d, co=%d", 
                                 ai, cii, (ai + cii), sum, co);
                    end
                end
                
                loop_was_skipped = 0;
            end
        end
        #5
        if (correct && ~loop_was_skipped)
            $display("Test Passed - %m");
        else
            $display("Test Failed - %m");
        $finish;
    end
endmodule
