# traffic-light-controller
Two-Road Traffic Light Controller using Moore Finite State Machine (FSM) and Verilog HDL.
Traffic Light Controller Using Moore FSM

1. Project Overview

The Traffic Light Controller is a digital system designed to control traffic signals at a two-road intersection.

The system controls two roads:

- Road A: North–South
- Road B: East–West

The controller ensures that only one road receives a green signal at a time, while the other road remains red. Yellow signals and all-red intervals are included to provide transition and clearance time.

2. FSM Model Selection

A Moore Finite State Machine (FSM) is used for this project.

In a Moore FSM, the outputs depend only on the present state and not directly on the input.

Why Moore FSM?

- Outputs depend only on the current state.
- Signal outputs remain stable during each state.
- The design is easy to understand and implement.
- It provides a predictable sequence of traffic signals.

3. States of the Traffic Light Controller

The controller consists of six states:

State| Road A| Road B
S0 – A_GREEN| Green| Red
S1 – A_YELLOW| Yellow| Red
S2 – ALL_RED_1| Red| Red
S3 – B_GREEN| Red| Green
S4 – B_YELLOW| Red| Yellow
S5 – ALL_RED_2| Red| Red

4. State Diagram
 
   <img width="582" height="530" alt="traffic drawio" src="https://github.com/user-attachments/assets/ffa4c659-926b-49d7-b67a-7a2a61887b37" />


The state diagram represents the sequence of operation of the traffic light controller.

"Traffic Light Controller State Diagram" (state_diagram.png)

The sequence of states is:

S0 → S1 → S2 → S3 → S4 → S5 → S0



5. State Transition

 <img width="714" height="764" alt="state table-Page-2 drawio" src="https://github.com/user-attachments/assets/541a01d6-d26d-4690-81a6-8fc5033bc2f1" />


The input "timer_done" controls the transition between states.

- When "timer_done = 0", the controller remains in the current state.
- When "timer_done = 1", the controller moves to the next state.

Present State| timer_done = 0| timer_done = 1
S0| S0| S1
S1| S1| S2
S2| S2| S3
S3| S3| S4
S4| S4| S5
S5| S5| S0
