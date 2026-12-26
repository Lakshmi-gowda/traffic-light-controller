module traffic_controller(
    input clk,
    input reset,
    input ped_button,

    output reg A_R, A_Y, A_G,
    output reg B_R, B_Y, B_G,
    output reg ped_walk
);

    // State encoding
    localparam S0 = 3'b000,
               S1 = 3'b001,
               S2 = 3'b010,
               S3 = 3'b011,
               S4 = 3'b100,
               S5 = 3'b101,
               S6 = 3'b110;

    // Traffic light timings
    parameter A_GREEN_TIME  = 10;
    parameter A_YELLOW_TIME = 3;
    parameter ALL_RED_TIME  = 2;
    parameter B_GREEN_TIME  = 10;
    parameter B_YELLOW_TIME = 3;

    // Pedestrian WALK duration
    parameter PED_WALK_TIME = 5;

    reg [2:0] state, next_state;
    reg [2:0] ped_return_state;

    reg [31:0] count;
    reg [31:0] duration;

    wire timer_done;

    // --------------------------------
    // 1. Pedestrian Synchronizer
    // --------------------------------

    reg sync1, sync2;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            sync1 <= 0;
            sync2 <= 0;
        end
        else begin
            sync1 <= ped_button;
            sync2 <= sync1;
        end
    end

    // --------------------------------
    // 2. Button Edge Detector
    // --------------------------------

    reg ped_sync_prev;

    always @(posedge clk or posedge reset) begin
        if (reset)
            ped_sync_prev <= 0;
        else
            ped_sync_prev <= sync2;
    end

    wire ped_new_press;
    assign ped_new_press = sync2 & ~ped_sync_prev;

    // --------------------------------
    // 3. Pedestrian Request Latch
    // --------------------------------

    reg ped_request;

    always @(posedge clk or posedge reset) begin
        if (reset)
            ped_request <= 0;

        else if (ped_new_press)
            ped_request <= 1;

        else if ((state == S2 || state == S5) &&
                 timer_done && ped_request)
            ped_request <= 0;
    end

    // --------------------------------
    // 4. State Register
    // --------------------------------

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S0;
            ped_return_state <= S0;
        end
        else begin
            state <= next_state;

            // Remember where to resume after WALK
            if (state == S2 && timer_done && ped_request)
                ped_return_state <= S3;

            else if (state == S5 && timer_done && ped_request)
                ped_return_state <= S0;
        end
    end

    // --------------------------------
    // 5. State Duration
    // --------------------------------

    always @(*) begin
        case (state)
            S0: duration = A_GREEN_TIME;
            S1: duration = A_YELLOW_TIME;
            S2: duration = ALL_RED_TIME;
            S3: duration = B_GREEN_TIME;
            S4: duration = B_YELLOW_TIME;
            S5: duration = ALL_RED_TIME;
            S6: duration = PED_WALK_TIME;
            default: duration = ALL_RED_TIME;
        endcase
    end

    // --------------------------------
    // 6. Timer Completion
    // --------------------------------

    assign timer_done = (count >= duration - 1);

    // --------------------------------
    // 7. Counter
    // --------------------------------

    always @(posedge clk or posedge reset) begin
        if (reset)
            count <= 0;
        else if (timer_done)
            count <= 0;
        else
            count <= count + 1;
    end

    // --------------------------------
    // 8. Next-State Logic
    // --------------------------------

    always @(*) begin
        next_state = state;

        case (state)

            S0:
                if (timer_done)
                    next_state = S1;

            S1:
                if (timer_done)
                    next_state = S2;

            S2: begin
                if (timer_done) begin
                    if (ped_request)
                        next_state = S6;
                    else
                        next_state = S3;
                end
            end

            S3:
                if (timer_done)
                    next_state = S4;

            S4:
                if (timer_done)
                    next_state = S5;

            S5: begin
                if (timer_done) begin
                    if (ped_request)
                        next_state = S6;
                    else
                        next_state = S0;
                end
            end

            S6: begin
                if (timer_done)
                    next_state = ped_return_state;
            end

            default:
                next_state = S0;

        endcase
    end

    // --------------------------------
    // 9. Moore Output Logic
    // --------------------------------

    always @(*) begin

        // Safe default outputs
        A_R = 1;
        A_Y = 0;
        A_G = 0;

        B_R = 1;
        B_Y = 0;
        B_G = 0;

        ped_walk = 0;

        case (state)

            S0: begin
                A_R = 0;
                A_G = 1;
            end

            S1: begin
                A_R = 0;
                A_Y = 1;
            end

            S2: begin
                // Both roads RED
            end

            S3: begin
                B_R = 0;
                B_G = 1;
            end

            S4: begin
                B_R = 0;
                B_Y = 1;
            end

            S5: begin
                // Both roads RED
            end

            S6: begin
                // Both roads RED
                ped_walk = 1;
            end

            default: begin
                // Both roads remain RED
            end

        endcase
    end

endmodule