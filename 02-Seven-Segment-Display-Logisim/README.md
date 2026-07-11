# Seven Segment Display Counter (Logisim)

## Overview
This project is a digital logic circuit built in **Logisim** that drives a **seven-segment display** to count sequentially from **0 to 9**. It demonstrates the use of counters, decoders, and combinational logic to control display output.

## Tools Required
- [Logisim](http://www.cburch.com/logisim/) or **Logisim Evolution** (recommended for better compatibility)

## How to Run
1. Open Logisim (or Logisim Evolution).
2. Load the `.circ` file from this folder (**File → Open**).
3. Click the clock/simulation toggle to start the circuit.
4. Observe the seven-segment display counting from 0 to 9, then rolling over.

## Circuit Design
- A **counter circuit** increments on each clock pulse (0 → 9, then resets/rolls over).
- The counter output feeds into a **BCD-to-seven-segment decoder**.
- The decoder output drives the individual segments (a–g) of the seven-segment display component.

## Notes
- Clock speed can be adjusted in Logisim's simulation settings to slow down or speed up the counting for demonstration purposes.
- Add screenshots of the circuit layout and running simulation to a `screenshots/` folder here for documentation purposes.

## Files
- `seven_segment.circ` — Main Logisim circuit file
- `screenshots/` — Circuit diagram and simulation screenshots
