`timescale 1ns/1ps

module traffic_controller_tb;

    reg clk;
    reg reset;

    wire A_R, A_Y, A_G;
    wire B_R, B_Y, B_G;

    // Connect the design
    traffic_controller uut (
        .clk(clk),
        .reset(reset),
        .A_R(A_R),
        .A_Y(A_Y),
        .A_G(A_G),
        .B_R(B_R),
        .B_Y(B_Y),
        .B_G(B_G)
    );

    // Generate clock: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Apply reset
    initial begin
        reset = 1;
        #20;
        reset = 0;
    end

    // Create waveform file
    initial begin
        $dumpfile("traffic_light.vcd");
        $dumpvars(0, traffic_controller_tb);
    end

    // Display output changes
    initial begin
        $monitor("Time=%0t | A: R=%b Y=%b G=%b | B: R=%b Y=%b G=%b",
                 $time, A_R, A_Y, A_G, B_R, B_Y, B_G);
    end

    // Run for 350 ns
    initial begin
        #350;
        $finish;
    end

endmodule