`timescale 1ns / 1ps

module tb_sequence_detector_110011;

    // Inputs
    reg clk;
    reg reset;
    reg d_in;
    reg mode;

    // Outputs
    wire d_out;

    // Instantiate the Unit Under Test (UUT)
    sequence_detector_110011 uut (
        .clk(clk), 
        .reset(reset), 
        .d_in(d_in), 
        .mode(mode), 
        .d_out(d_out)
    );


    always #5 clk = ~clk;

    initial begin
        // Initialize Inputs
        clk = 0;
        reset = 1;
        d_in = 0;
        mode = 0;

        // Apply Reset
        #20;
        reset = 0;
        @(posedge clk);
        #1; // Step slightly past the clock edge


        $display("NON-OVERLAPPING MODE");
        mode = 0;
        
        // First '110011' pattern
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        
        if (d_out === 1'b1) $display("[PASS] First 110011 detected in Non-Overlapping mode.");
        else                $display("[FAIL] First 110011 missed in Non-Overlapping mode.");
        
        // Second '110011' pattern right after
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        
        if (d_out === 1'b1) $display("[PASS] Second 110011 detected in Non-Overlapping mode.");
        else                $display("[FAIL] Second 110011 missed in Non-Overlapping mode.");

        // Clear FSM pipeline
        d_in = 0; @(posedge clk); #1;


        $display("OVERLAPPING MODE");

        
        reset = 1; #10; reset = 0; @(posedge clk); #1;
        mode = 1;

        // Send first complete '110011'
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        
        if (d_out === 1'b1) $display("[PASS] Initial sequence detected in Overlapping mode.");
        else                $display("[FAIL] Initial sequence missed in Overlapping mode.");

        // Send '0011' to look for the overlap match using the trailing bits
        d_in = 0; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        
        if (d_out === 1'b1) $display("[PASS] Overlapping sequence successfully detected!");
        else                $display("[FAIL] Overlapping sequence was NOT detected.");


        $display("FALSE ALARM / BROKEN PATTERNS");
        reset = 1; #10; reset = 0; @(posedge clk); #1;
        
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        d_in = 0; @(posedge clk); #1; // The break point
        d_in = 1; @(posedge clk); #1;
        d_in = 1; @(posedge clk); #1;
        
        if (d_out === 1'b0) $display("[PASS] Correctly ignored the broken pattern sequence.");
        else                $display("[FAIL] False positive trigger detected on broken sequence!");

        #40;
        $display("\nSimulation Complete.");
        $finish;
    end

endmodule