`timescale 1ns/1ps

module traffic_controller_tb;

    reg clk;
    reg reset;
    reg ped_button;

    wire A_R, A_Y, A_G;
    wire B_R, B_Y, B_G;
    wire ped_walk;

    integer walk_cycles;
    integer walk_count;
    integer timeout;
    reg was_ped_walk;

    // Instantiate the Week 3 controller
    traffic_controller uut (
        .clk(clk),
        .reset(reset),
        .ped_button(ped_button),
        .A_R(A_R),
        .A_Y(A_Y),
        .A_G(A_G),
        .B_R(B_R),
        .B_Y(B_Y),
        .B_G(B_G),
        .ped_walk(ped_walk)
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    // Continuous safety checker
    always @(posedge clk) begin
        #1;

        if (!reset) begin

            // Both roads must never be GREEN together
            if (A_G && B_G)
                $fatal(1, "SAFETY ERROR: Both roads are GREEN!");

            // Pedestrians can WALK only when both roads are RED
            if (ped_walk && (!A_R || !B_R))
                $fatal(1, "SAFETY ERROR: Pedestrian WALK with unsafe traffic lights!");

            // Road A must have exactly one active light
            case ({A_R, A_Y, A_G})
                3'b100, 3'b010, 3'b001: ;
                default: $fatal(1, "SAFETY ERROR: Invalid Road A lights!");
            endcase

            // Road B must have exactly one active light
            case ({B_R, B_Y, B_G})
                3'b100, 3'b010, 3'b001: ;
                default: $fatal(1, "SAFETY ERROR: Invalid Road B lights!");
            endcase

        end
    end

    // Check pedestrian WALK duration
    always @(posedge clk) begin
        #1;

        if (reset) begin
            was_ped_walk = 0;
            walk_cycles = 0;
        end
        else begin
            if (ped_walk) begin
                if (!was_ped_walk)
                    walk_cycles = 1;
                else
                    walk_cycles = walk_cycles + 1;

                was_ped_walk = 1;
            end
            else begin
                if (was_ped_walk) begin
                    if (walk_cycles != 5)
                        $fatal(1, "ERROR: WALK duration is not 5 cycles!");

                    $display("Pedestrian WALK completed: 5 cycles");
                    walk_count = walk_count + 1;
                end

                was_ped_walk = 0;
            end
        end
    end

    // Button press task
    // Keeps the button HIGH for the requested number of clock cycles
    task press_button;
        input integer cycles;
        begin
            @(negedge clk);
            ped_button = 1;

            repeat (cycles)
                @(negedge clk);

            ped_button = 0;
        end
    endtask

    // Wait until pedestrian WALK begins
    task wait_for_walk;
        begin
            timeout = 0;

            while ((ped_walk !== 1'b1) && (timeout < 200)) begin
                @(posedge clk);
                #2;
                timeout = timeout + 1;
            end

            if (ped_walk !== 1'b1)
                $fatal(1, "ERROR: Pedestrian request was not served!");

            $display("Pedestrian WALK started successfully");
        end
    endtask

    // Wait until pedestrian WALK ends
    task wait_for_walk_end;
        begin
            timeout = 0;

            while ((ped_walk === 1'b1) && (timeout < 200)) begin
                @(posedge clk);
                #2;
                timeout = timeout + 1;
            end

            if (ped_walk === 1'b1)
                $fatal(1, "ERROR: Pedestrian WALK did not end!");
        end
    endtask

    // Main test sequence
    initial begin

        clk = 0;
        reset = 1;
        ped_button = 0;

        walk_cycles = 0;
        walk_count = 0;
        was_ped_walk = 0;

        $dumpfile("traffic.vcd");
        $dumpvars(0, traffic_controller_tb);

        $display("----------------------------------");
        $display("WEEK 3 PEDESTRIAN CONTROLLER TEST");
        $display("----------------------------------");

        repeat (2) @(negedge clk);
        reset = 0;

        // Test 1: Normal traffic operation
        $display("TEST 1: Normal traffic operation");
        repeat (35) @(posedge clk);

        // Test 2: Short, sampled button press
        $display("TEST 2: Short button press");
        press_button(3);
        wait_for_walk;
        wait_for_walk_end;

        // Test 3: Long button hold
        $display("TEST 3: Long button hold");
        wait (B_G == 1);
        press_button(15);
        wait_for_walk;
        wait_for_walk_end;

        // Test 4: Button press during Road A GREEN
        $display("TEST 4: Request during Road A GREEN");
        wait (A_G == 1);
        press_button(3);
        wait_for_walk;
        wait_for_walk_end;

        // Test 5: Button press during Road B GREEN
        $display("TEST 5: Request during Road B GREEN");
        wait (B_G == 1);
        press_button(3);
        wait_for_walk;
        wait_for_walk_end;

        $display("----------------------------------");
        $display("ALL TESTS COMPLETED SUCCESSFULLY");
        $display("Total WALK phases: %0d", walk_count);
        $display("SAFETY CHECK: PASSED");
        $display("----------------------------------");

        $finish;
    end

endmodule