`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:          Tel Aviv University
// Engineer:        Ofek shpaizer and Ben steinmann
// 
// Create Date:      05/05/2019 08:59:38 PM
// Design Name:      EE3 lab1
// Module Name:      Ctl
// Project Name:     Electrical Lab 3, FPGA Experiment #1
// Target Devices:   Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:    Vivado 2016.4
// Description:      Control module that receives reset,trig and split inputs from the buttons
//                   outpputs the init_regs and count_enabled level signals that should govern the 
//                   operation of the Counter module.
// Dependencies:     None
//
// Revision: 	     3.0
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module Ctl(clk, reset, trig, split, init_regs, count_enabled);

   input clk, reset, trig, split;
   output init_regs, count_enabled;
   
   //Internal Constants
   localparam SIZE = 3;
   // One-Hot Encoding:
   // IDLE     = 001 (bit 0 is '1')
   // COUNTING = 010 (bit 1 is '1')
   // PAUSED   = 100 (bit 2 is '1')
   localparam IDLE  = 3'b001, COUNTING = 3'b010, PAUSED = 3'b100 ;
   reg [SIZE-1:0] 	  state;

   //Transition Function 
   always @(posedge clk)
     begin
        if (reset)
          state <= IDLE;
        else
          // State Transitions Logic
          case (state)
              IDLE: begin
                  if (trig) 
                      state <= COUNTING; 
                  else
                      state <= IDLE;
              end
              
              COUNTING: begin
                  if (trig) 
                      state <= PAUSED;   
                  else
                      state <= COUNTING;
              end
              
              PAUSED: begin
                  if (trig) 
                      state <= COUNTING; 
                  else if (split) 
                      state <= IDLE;     
                  else
                      state <= PAUSED;
              end
              
              default: state <= IDLE;
          endcase
     end
      
   //Output Function 
   
   assign init_regs     = state[0]; // Active high only when state is IDLE (001)
   assign count_enabled = state[1]; // Active high only when state is COUNTING (010)

endmodule