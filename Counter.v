`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:         Tel Aviv University
// Engineer:        Ofek shpaizer and Ben steinmann
// 
// Create Date:     05/05/2019 00:19 AM
// Design Name:     EE3 lab1
// Module Name:     Counter
// Project Name:    Electrical Lab 3, FPGA Experiment #1
// Target Devices:  Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:   Vivado 2016.4
// Description:     a counter that advances its reading as long as time_reading 
//                  signal is high and zeroes its reading upon init_regs=1 input.
//                  the time_reading output represents: 
//                  {dekaseconds,seconds}
// Dependencies:    Lim_Inc
//
// Revision         3.0
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module Counter(clk, init_regs, count_enabled, time_reading);

   parameter CLK_FREQ = 100000000;// in Hz
   
   input clk, init_regs, count_enabled;
   output [7:0] time_reading;

   reg [$clog2(CLK_FREQ)-1:0] clk_cnt;
   reg [3:0] ones_seconds;    
   reg [3:0] tens_seconds;      
   
   // Wires for output 
    // These wires capture the next state calculated by the combinatorial Lim_Inc modules
    
    wire [$clog2(CLK_FREQ)-1:0] next_clk_cnt;
    wire tick_1hz; // This is the carry-out from the frequency divider
    
    wire [3:0] next_ones;
    wire co_ones;  // Carry-out from seconds (units)
    
    wire [3:0] next_tens;
    wire co_tens;  // Carry-out from tens (not strictly needed for output, but part of module)

    // --- FILL HERE THE LIMITED-COUNTER INSTANCES ---
    
    // Divider Stage: Counts system clocks up to CLK_FREQ
    // Generates a 'tick' (carry out) every 1 second.
    Lim_Inc #(.L(CLK_FREQ)) divider_inst (
        .a(clk_cnt),
        .ci(count_enabled), // Increment only if counting is enabled
        .sum(next_clk_cnt),
        .co(tick_1hz)       // Becomes 1 when we wrap around (1 second passed)
    );

    // Units Stage: Counts 0-9
    Lim_Inc #(.L(10)) units_inst (
        .a(ones_seconds),
        .ci(tick_1hz),      // Increment only when the divider ticks
        .sum(next_ones),
        .co(co_ones)        // Becomes 1 when we wrap from 9 to 0
    );

    // Tens Stage: Counts 0-9 (Tens of seconds)
    Lim_Inc #(.L(10)) tens_inst (
        .a(tens_seconds),
        .ci(co_ones),       // Increment only when units wrap around
        .sum(next_tens),
        .co(co_tens)
    );
   
   //Synchronous 
   always @(posedge clk)
     begin
        // FILL HERE THE ADVANCING OF THE REGISTERS AS A FUNCTION OF init_regs, count_enabled
        if (init_regs) begin
            // Reset logic: zero all registers
            clk_cnt      <= 0;
            ones_seconds <= 0;
            tens_seconds <= 0;
        end
        else begin
            // Update registers with the "next" values calculated by Lim_Inc
            clk_cnt      <= next_clk_cnt;
            ones_seconds <= next_ones;
            tens_seconds <= next_tens;
        end
    end

    // Drive the output port
    assign time_reading = {tens_seconds, ones_seconds};

endmodule
