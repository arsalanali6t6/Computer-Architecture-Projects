# MIPS Arithmetic Processing Unit (APU)

## Overview
This project implements an **Arithmetic Processing Unit (APU)** in MIPS assembly language, simulated using the **MARS 4.5** MIPS simulator. It includes core arithmetic operations along with a cache simulation component.

## Tools Required
- [MARS 4.5 MIPS Simulator](http://courses.missouristate.edu/kenvollmar/mars/) (or any compatible MIPS simulator)
- Java Runtime Environment (required to run MARS)

## How to Run
1. Open MARS 4.5.
2. Load the `.asm` file from this folder (**File → Open**).
3. Assemble the program (**Run → Assemble**, or `F3`).
4. Run the program (**Run → Go**, or `F5`).
5. Use the **Data Segment** and **Registers** tabs to observe results during execution.

## Features
- Arithmetic operations implemented directly in MIPS assembly
- Cache simulation logic, including correct tag computation derived from the loop counter (rather than the raw memory address), ensuring accurate cache behavior tracking
- Step-by-step execution can be traced using MARS's built-in debugger

## Notes
- Make sure the correct memory configuration is selected in MARS if the cache simulation depends on specific memory settings.
- Add screenshots of program output / register state to a `screenshots/` folder here for documentation purposes.

## Files
- `apu.asm` — Main MIPS assembly source file
- `screenshots/` — Output and execution screenshots
