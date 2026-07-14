`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:          Tel Aviv University
// Engineer:         Ofek shpaizer and Ben steinmann
// 
// Create Date:      05/05/2019 00:19 AM
// Design Name:      EE3 lab1
// Module Name:      Stash
// Project Name:     Electrical Lab 3, FPGA Experiment #1
// Target Devices:   Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:    Vivado 2016.4
// Description:      a Stash that stores all the samples in order upon sample_in and sample_in_valid.
//                   It exposes the chosen sample by sample_out and the exposed sample can be changed by next_sample. 
// Dependencies:     Lim_Inc
//
// Revision          1.0
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module Stash(clk, reset, sample_in, sample_in_valid, next_sample, sample_out);

    parameter DEPTH = 5;
    
    input clk, reset, sample_in_valid, next_sample;
    input [7:0] sample_in;
    output [7:0] sample_out;
   
    // Internal Registers and Wires 
    
    // Calculate pointer width based on DEPTH
    localparam PTR_WIDTH = $clog2(DEPTH);
    
    // The Memory Array (Stash)
    reg [7:0] memory [0:DEPTH-1];
    
    // Pointers
    reg [PTR_WIDTH-1:0] wr_ptr; // Points to the next slot to write
    reg [PTR_WIDTH-1:0] rd_ptr; // Points to the currently displayed slot
    
    // Lim_Inc Outputs (Next state logic for pointers)
    wire [PTR_WIDTH-1:0] next_wr_ptr_val;
    wire [PTR_WIDTH-1:0] next_rd_ptr_val;
    
    // Wires for unused carry-outs
    wire co_wr, co_rd;

    // Write Pointer Logic 
    // Increments wrap-around when DEPTH is reached
    Lim_Inc #(.L(DEPTH)) write_indexer (
        .a(wr_ptr),
        .ci(sample_in_valid), // Increment only when valid sample arrives
        .sum(next_wr_ptr_val),
        .co(co_wr)
    );

    // Read Pointer Logic (Navigation)
    // Increments wrap-around when DEPTH is reached
    Lim_Inc #(.L(DEPTH)) read_indexer (
        .a(rd_ptr),
        .ci(next_sample),     // Increment when user presses "next"
        .sum(next_rd_ptr_val),
        .co(co_rd)
    );

    // Synchronous Logic 
    integer i;
    
    always @(posedge clk) begin
        if (reset) begin
            // Reset logic: Clear memory and pointers
            wr_ptr <= 0;
            rd_ptr <= 0;
            for (i = 0; i < DEPTH; i = i + 1) begin
                memory[i] <= 8'b0;
            end
        end
        else begin
            // Write Operation 
            if (sample_in_valid) begin
                memory[wr_ptr] <= sample_in; // Store the data
                wr_ptr <= next_wr_ptr_val;   // Advance write pointer
            end
            
            // Read Pointer Update Logic 
            // Expose the new sample regardless of the next_sample logic 
            if (sample_in_valid) begin
                // If we just captured a sample, jump view to it immediately.
                // We assign 'wr_ptr' (current) because that's where we just wrote.
                rd_ptr <= wr_ptr; 
            end
            else begin
                // Otherwise, perform normal navigation (next_sample)
                rd_ptr <= next_rd_ptr_val;
            end
        end
    end

    // Output Assignment - CHANGED FOR IMMEDIATE VISIBILITY
    // If a new sample is arriving (valid=1), show it directly (Bypass).
    // Otherwise, show what is stored in memory at rd_ptr.
    assign sample_out = (sample_in_valid) ? sample_in : memory[rd_ptr];

endmodule