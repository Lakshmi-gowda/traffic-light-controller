# Week 3 – Traffic Light Controller with Pedestrian Button

## 1. Project Overview

In Week 1 and Week 2, I designed and implemented a two-road traffic light controller using a Moore Finite State Machine (FSM).

In Week 3, I extended the same controller by adding a pedestrian button.

When a pedestrian presses the button, the controller remembers the request and provides a WALK phase when it is safe to stop vehicle traffic.

The main objective is to allow pedestrians to cross safely without interrupting the normal traffic sequence.

## 2. What Is New in Week 3?

The following features were added to the existing traffic light controller:

- Pedestrian button input.
- Two-stage synchronizer.
- Edge detection.
- Pedestrian request latch.
- New pedestrian WALK state.
- Pedestrian WALK timer.
- Safety checking through the testbench.

## 3. Understanding the New Concepts

### 3.1 Asynchronous and Synchronous Signals

**What is an asynchronous signal?**

Our clock is a periodic signal generated inside the digital system. However, a pedestrian button is pressed manually by a person.

We cannot guarantee that the button will be pressed exactly at the clock edge.

Therefore, the button signal is asynchronous with respect to the controller's clock.

**What is a synchronous signal?**

A synchronous signal is one that is coordinated with the system clock. Its value is sampled or updated according to clock edges.

**Why do we need synchronization?**

Our FSM works according to the clock. If an external button signal changes very close to a clock edge, it may violate the flip-flop's setup or hold-time requirements.

This can cause metastability.

### 3.2 Metastability

Metastability is a temporary unstable condition in a flip-flop.

Normally, a flip-flop stores either logic 0 or logic 1. But if its input changes too close to the active clock edge, it may temporarily fail to settle to a valid logic level.

It is not that the flip-flop permanently gets confused. It may take some extra time to settle.

**Why is metastability a problem?**

If an unstable output reaches other parts of the circuit, it can cause unpredictable behaviour.

### 3.3 Two-Flip-Flop Synchronizer

To reduce the probability of metastability propagating into the FSM, we use two flip-flops connected in series.

```verilog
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
```

**How does it work?**

1. The first flip-flop samples the external pedestrian button.
2. The second flip-flop receives the first flip-flop's previous output.
3. The second stage gives the first stage additional time to settle before the signal is used by the rest of the controller.

This reduces the probability of metastability propagating. It does not completely eliminate metastability.

### 3.4 Edge Detection

**Why do we need edge detection?**

Suppose a pedestrian holds the button for several clock cycles.

Without edge detection, the controller could interpret the continuously HIGH signal as repeated requests.

We only want to identify a new button press, not every clock cycle during which the button remains HIGH.

We use:

```verilog
ped_new_press = sync2 & ~ped_sync_prev;
```

Here:

- `sync2` is the synchronized button signal.
- `ped_sync_prev` stores the previous synchronized value.
- `~` means NOT.
- `&` means AND.

The expression detects a rising edge, which means a transition from 0 to 1.

| Previous value | Current value | New press? |
|---|---|---|
| 0 | 0 | No |
| 0 | 1 | Yes |
| 1 | 1 | No |
| 1 | 0 | No |

Therefore, even if the pedestrian holds the button HIGH, only the initial rising edge is detected.

### 3.5 Pedestrian Request Latch

**What is a latch in this context?**

A request latch is a storage mechanism that remembers a pedestrian request until the controller can serve it.

Imagine a pedestrian presses the button while Road A is GREEN.

We cannot immediately turn the traffic signal RED and start the pedestrian crossing. The controller must first complete the appropriate traffic sequence.

Therefore, the request must be remembered.

The `ped_request` signal stores this information:

- A new button press sets the request.
- The controller checks for the request at a safe all-red phase.
- When the pedestrian WALK phase is scheduled, the request is cleared.

This ensures that a request is not lost just because it arrives during a vehicle GREEN or YELLOW phase.

### 3.6 New Pedestrian WALK State

In Week 2, our FSM had six states:

| State | Road A | Road B |
|---|---|---|
| S0 | GREEN | RED |
| S1 | YELLOW | RED |
| S2 | RED | RED |
| S3 | RED | GREEN |
| S4 | RED | YELLOW |
| S5 | RED | RED |

In Week 3, we add one more state:

| State | Road A | Road B | Pedestrian |
|---|---|---|---|
| S6 | RED | RED | WALK |

During S6:

- Road A must be RED.
- Road B must be RED.
- Pedestrian WALK must be HIGH.

This prevents pedestrians from receiving a WALK signal while either road has a vehicle GREEN or YELLOW signal.

### 3.7 Pedestrian WALK Timer

We use a timer to decide how long the pedestrian WALK phase should remain active.

For this project:

`PED_WALK_TIME = 5`

This means the pedestrian WALK phase is designed to last five clock cycles.

When the timer completes, the controller leaves S6 and returns to the appropriate traffic state.

### 3.8 Remembering the Return State

After the pedestrian crossing finishes, the controller should resume the correct traffic sequence.

For this purpose, we use `ped_return_state`.

It remembers which traffic state should follow the pedestrian WALK phase.

For example:

- If the pedestrian phase is inserted after S2, the controller resumes at S3.
- If the pedestrian phase is inserted after S5, the controller resumes at S0.

This allows the normal traffic sequence to continue correctly.

## 4. Updated State Sequence

The normal traffic sequence is:

`S0 → S1 → S2 → S3 → S4 → S5 → S0`

When a pedestrian request is waiting, the controller can insert S6 at an appropriate all-red point:

`S2 → S6 → S3`

or

`S5 → S6 → S0`

The pedestrian phase does not interrupt a vehicle GREEN phase immediately.

## 5. Safety Conditions

The following conditions must always be satisfied:

1. Road A and Road B must never be GREEN simultaneously.
2. Pedestrian WALK must only be HIGH when both roads are RED.
3. Each road must have exactly one active vehicle light: RED, YELLOW, or GREEN.
4. The controller must return to the correct traffic state after the pedestrian phase.

These conditions are checked continuously in the testbench.

## 6. Testbench and Button Scenarios

The testbench applies different inputs to verify the controller.

| Test | Scenario | Purpose |
|---|---|---|
| 1 | Normal traffic operation | Checks the normal FSM sequence without a pedestrian request. |
| 2 | Short button press | Checks whether a button press is captured. |
| 3 | Long button hold | Checks whether holding the button causes repeated requests. |
| 4 | Button press during Road A GREEN | Checks whether the request is remembered until a safe phase. |
| 5 | Button press during Road A YELLOW | Checks request handling during the yellow phase. |
| 6 | Button press during Road B GREEN | Checks request handling during the second road's green phase. |
| 7 | Button press during Road B YELLOW | Checks request handling during the second road's yellow phase. |
| 8 | Two separate button presses | Tests separate pedestrian requests. |

## 7. Safety Checker in the Testbench

The testbench continuously monitors the output signals.

If both roads become GREEN simultaneously, the testbench reports an error.

If pedestrian WALK becomes HIGH while either road is not RED, the testbench reports an error.

It also checks that each road has exactly one active vehicle light.

The `$fatal` system task stops the simulation when a safety condition is violated.
