`timescale 1ns/10ps
//////////////////////////////////////////////////////////////////////////////////
// Company:          Tel Aviv University
// Engineer:         Ofek shpaizer and Ben steinmann
// 
// Create Date:      05/05/2019 01:28AM
// Design Name:      EE3 lab1
// Module Name:      Stopwatch
// Project Name:     Electrical Lab 3, FPGA Experiment #1
// Target Devices:   Xilinx BASYS3 Board, FPGA model XC7A35T-lcpg236C
// Tool versions:    Vivado 2016.4
// Description:      Top module of the stopwatch circuit. Displays 2 independent 
//                   stopwatches on the 4 digits of the 7-segment component.
//                   Uses btnC as reset, btnU as trigger, and btnR as split button to
//                   control the currently selected stopwatch.
//                   Pressing btnL at any time - toggles the selection between the 
//                   left hand side (LHS) and the RHS stopwatches.
//                   The stopwatch's time reading is outputted using an, seg and dp signals
//                   that should be connected to the 4-digit-7-segment display and driven
//                   by 100MHz clock. 
// Dependencies:     Debouncer, Ctl, Counter, Seg_7_Display
//
// Revision:         3.0
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module Stopwatch(clk, btnC, btnU, btnR, btnL, btnD, seg, an, dp, led_left, led_right); 

    input   clk, btnC, btnU, btnR, btnL, btnD; 
    output  wire [6:0] seg;
    output  wire [3:0] an;
    output  wire        dp; 
    output  wire [2:0] led_left;
    output  wire [2:0] led_right;

    wire [15:0] time_reading;
    wire trig, split, reset, toggle;
    wire trig_right, split_right, init_regs_right, count_enabled_right;
    wire trig_left, split_left, init_regs_left, count_enabled_left;
    reg selected_stopwatch;
    
    // FILL HERE INSTANTIATIONS 
    
    // Debouncers (Filtering the raw button inputs)
    wire sample; // Debounced signal for btnD
    
    Debouncer db_c (.clk(clk), .input_unstable(btnC), .output_stable(reset));
    Debouncer db_u (.clk(clk), .input_unstable(btnU), .output_stable(trig));
    Debouncer db_r (.clk(clk), .input_unstable(btnR), .output_stable(split));
    Debouncer db_l (.clk(clk), .input_unstable(btnL), .output_stable(toggle));
    Debouncer db_d (.clk(clk), .input_unstable(btnD), .output_stable(sample)); // Required for Stash

    // Toggle Logic (Selector)
    // 0 = Left (Stopwatch), 1 = Right (Stash)
    always @(posedge clk or posedge reset) begin
        if (reset)
            selected_stopwatch <= 0;
        else if (toggle)
            selected_stopwatch <= ~selected_stopwatch;
    end
    
    // LEDs Indication
    assign led_left  = (selected_stopwatch == 0) ? 3'b111 : 3'b000;
    assign led_right = (selected_stopwatch == 1) ? 3'b111 : 3'b000;

    // Routing Logic (MUX)
    // Directs the control signals (btnU/btnR) to the selected module
    
    // Left side (Stopwatch) gets signals only when selected_stopwatch == 0
    assign trig_left  = (selected_stopwatch == 0) ? trig : 0;
    assign split_left = (selected_stopwatch == 0) ? split : 0;
    
    // Right side (Stash) gets 'trig' (as next_sample) only when selected_stopwatch == 1
    assign trig_right = (selected_stopwatch == 1) ? trig : 0;
    assign split_right = (selected_stopwatch == 1) ? split : 0; 

    // Modules Implementation
    
    //  Left Hand Side: Stopwatch 
    wire [7:0] time_left;
    
    Ctl ctl_lhs (
        .clk(clk), 
        .reset(reset), 
        .trig(trig_left), 
        .split(split_left), 
        .init_regs(init_regs_left), 
        .count_enabled(count_enabled_left)
    );
    
    Counter #(.CLK_FREQ(100000000)) cnt_lhs (
        .clk(clk), 
        .init_regs(init_regs_left), 
        .count_enabled(count_enabled_left), 
        .time_reading(time_left)
    );

    //               SPLIT / FREEZE DISPLAY LOGIC
   
    reg [7:0] frozen_value;    // Register for saving the frozen time
    reg is_frozen;             // indicator for if want to display last frozen time

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            is_frozen <= 0;
            frozen_value <= 0;
        end
        else begin
            // Unfreeze when Trigger is pressed (Transition to PAUSE/IDLE/COUNTING)
            if (trig_left) begin
                is_frozen <= 0; 
            end
            // Freeze / Update Snapshot when Split is pressed AND Counting
            else if (split_left && count_enabled_left) begin
                frozen_value <= time_left; // Storing the frozen time when pressed split
                is_frozen <= 1;            // Set the indicator to 1
            end
        end
    end

    // Wire to display frozen time, then MUX to choose if we want frozen time or counting time
    wire [7:0] displayed_time_left;
    assign displayed_time_left = (is_frozen) ? frozen_value : time_left;

    // Right Hand Side: Stash 
    wire [7:0] time_right;
    
    // Stash connects directly to 'time_left' (the running counter), NOT 'displayed_time_left'. 
    // Even if display is frozen, Stash captures the REAL running time.
    Stash stash_rhs (
        .clk(clk), 
        .reset(reset), 
        .sample_in(time_left), 
        .sample_in_valid(sample), 
        .next_sample(trig_right), 
        .sample_out(time_right)
    );

    // Display Integration
    // Use the processed 'displayed_time_left' instead of the raw 'time_left'
    assign time_reading = {displayed_time_left, time_right}; 
    
    Seg_7_Display display (
        .x(time_reading),
        .clk(clk),
        .clr(reset),
        .a_to_g(seg),
        .an(an),
        .dp(dp)
    );

endmodule