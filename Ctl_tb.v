`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:          Tel Aviv University
// Engineer:         Ofek shpaizer and Ben steinmann
// 
// Create Date:      05/05/2019 02:59:38 AM
// Design Name:      EE3 lab1
// Module Name:      Ctl_tb
// Project Name:     Electrical Lab 3, FPGA Experiment #1
// Target Devices:   Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:    Vivado 2016.4
// Description:      test bennch for the control.
// Dependencies:     None
//
// Revision: 		3.0
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module Ctl_tb();

    reg clk, reset, trig, split, correct, loop_was_skipped;
    wire init_regs, count_enabled;
    //integer ai,cii;
    
    // Instantiate the UUT (Unit Under Test)
    Ctl uut (
        .clk(clk),
        .reset(reset),
        .trig(trig),
        .split(split),
        .init_regs(init_regs),
        .count_enabled(count_enabled)
    );
    
    initial begin
        correct = 1;
        clk = 0; 
        reset = 1; 
        trig = 0;
        split = 0;
        loop_was_skipped = 0; // Initialize unused variable to avoid warnings
        
        #10
        reset = 0; 
        // Check IDLE State: Expect Init=1, Enable=0
        correct = correct & init_regs & ~count_enabled;
        
        #20
        // FILL HERE - TEST VARIOUS STATE TRANSITION 
        // AND COMPARE AGAINST EXPECTED OUTPUT SIGNALS

        // Test Transition: IDLE -> COUNTING
        // Action: Pulse 'trig'
        // Expected: init_regs=0, count_enabled=1
        trig = 1; 
        #10; // 1 clock cycle pulse
        trig = 0;
        #10; // Wait for output to settle
        
        correct = correct & ~init_regs & count_enabled;

        // Test Transition: COUNTING -> PAUSED
        // Action: Pulse 'trig'
        // Expected: init_regs=0, count_enabled=0

        trig = 1; 
        #10; 
        trig = 0;
        #10; 
        
        correct = correct & ~init_regs & ~count_enabled;

       
        // Test Transition: PAUSED -> COUNTING (Resume)
        // Action: Pulse 'trig'
        // Expected: init_regs=0, count_enabled=1
       
        trig = 1; 
        #10; 
        trig = 0;
        #10; 
        
       
        correct = correct & ~init_regs & count_enabled;

        
        //  Return to PAUSED (to test Split functionality next)
        
        trig = 1; 
        #10; 
        trig = 0;
        #10; 
        
        
        // Test Transition: PAUSED -> IDLE (via Split)
        // Action: Pulse 'split'
        // Expected: init_regs=1, count_enabled=0
        
        split = 1;
        #10;
        split = 0;
        #10;

        
        correct = correct & init_regs & ~count_enabled;

        #10        
        
          
        if (correct)
            $display("Test Passed - %m");
        else
            $display("Test Failed - %m");
        $finish;
    end
    
    always #5 clk = ~clk;
    
endmodule