`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:          Tel Aviv University
// Engineer:         Ofek shpaizer and Ben steinmann
// 
// Create Date:      05/05/2019 02:59:38 AM
// Design Name:      EE3 lab1
// Module Name:      Stash_tb
// Project Name:     Electrical Lab 3, FPGA Experiment #1
// Target Devices:   Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:    Vivado 2016.4
// Description:      test bennch for the stash.
// Dependencies:     None
//
// Revision: 		1.0
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module Stash_tb();

    reg clk, reset, sample_in_valid, next_sample, correct, loop_was_skipped;
    reg [7:0] sample_in;
    wire [7:0] sample_out;
    integer ini;
    
    // Instantiate the UUT (Unit Under Test)
    Stash #(.DEPTH(5)) uut (
        .clk(clk),
        .reset(reset),
        .sample_in(sample_in),
        .sample_in_valid(sample_in_valid),
        .next_sample(next_sample),
        .sample_out(sample_out)
    );
    
    initial begin
        correct = 1;
        clk = 0; 
        reset = 1; 
        loop_was_skipped = 1;
        
        // Initialize inputs
        sample_in = 0;
        sample_in_valid = 0;
        next_sample = 0;

        #6
        reset = 0;
        
        // --- LOOP 1: WRITE & IMMEDIATE VISIBILITY TEST ---
        for( ini=0; ini<7; ini=ini+1 ) begin
            
            // Write Mode
            sample_in = ini;      
            sample_in_valid = 1;  
            next_sample = 0;
            
            // Check immediate visibility 
            #5; 
            if (sample_out !== ini) correct = 0;

            // Check retention (drop valid to 0)
            #5 sample_in_valid = 0; 
            if (sample_out !== ini) correct = 0;
            
            loop_was_skipped = 0;
        end
        
        // --- LOOP 2: NAVIGATION TEST (READ MODE) ---
        // Stash now holds values {2, 3, 4, 5, 6}
        
        sample_in_valid = 0; 
        
        for( ini=0; ini<5; ini=ini+1 ) begin
            
            // PRESS BUTTON
            next_sample = 1;  
            #10;              // Hold button for 1 clock cycle
            
            // RELEASE BUTTON
            next_sample = 0;  
            #10;              // Wait 1 clock cycle BEFORE clicking again
            
            // Check for valid output
            if (sample_out === 8'bx) begin
                 correct = 0;
            end
        end

        #5
        if (correct && ~loop_was_skipped)
            $display("Test Passed - %m");
        else
            $display("Test Failed - %m");
        $finish;
    end
    
    always #5 clk = ~clk;
    
endmodule