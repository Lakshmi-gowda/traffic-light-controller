`timescale 1ns/1ps

module traffic_controller(
    input clk,
    input reset,
    output reg A_R, A_Y, A_G,
    output reg B_R, B_Y, B_G
);

    // State encoding
    localparam S0 = 3'b000,
               S1 = 3'b001,
               S2 = 3'b010,
               S3 = 3'b011,
               S4 = 3'b100,
               S5 = 3'b101;

    // Suggested timings in clock cycles
    parameter A_GREEN_TIME  = 10;
    parameter A_YELLOW_TIME = 3;
    parameter ALL_RED_TIME  = 2;
    parameter B_GREEN_TIME  = 10;
    parameter B_YELLOW_TIME = 3;

    reg [2:0] state, next_state;
    reg [31:0] count;
    reg [31:0] duration;

    wire timer_done;

    // State register
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= S0;
        else
            state <= next_state;
    end

    // State duration
    always @(*) begin
        case (state)
            S0: duration = A_GREEN_TIME;
            S1: duration = A_YELLOW_TIME;
            S2: duration = ALL_RED_TIME;
            S3: duration = B_GREEN_TIME;
            S4: duration = B_YELLOW_TIME;
            S5: duration = ALL_RED_TIME;
            default: duration = ALL_RED_TIME;
        endcase
    end

    // Timer completion
    assign timer_done = (count >= duration - 1);

    // Counter
    always @(posedge clk or posedge reset) begin
        if (reset)
            count <= 0;
        else if (timer_done)
            count <= 0;
        else
            count <= count + 1;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;

        case (state)
            S0: if (timer_done) next_state = S1;
            S1: if (timer_done) next_state = S2;
            S2: if (timer_done) next_state = S3;
            S3: if (timer_done) next_state = S4;
            S4: if (timer_done) next_state = S5;
            S5: if (timer_done) next_state = S0;
            default: next_state = S0;
        endcase
    end

    // Moore output logic
    always @(*) begin
        A_R = 0; A_Y = 0; A_G = 0;
        B_R = 0; B_Y = 0; B_G = 0;

        case (state)
            S0: begin A_G = 1; B_R = 1; end
            S1: begin A_Y = 1; B_R = 1; end
            S2: begin A_R = 1; B_R = 1; end
            S3: begin A_R = 1; B_G = 1; end
            S4: begin A_R = 1; B_Y = 1; end
            S5: begin A_R = 1; B_R = 1; end
            default: begin A_R = 1; B_R = 1; end
        endcase
    end

endmodule