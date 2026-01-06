# FPGA Real-Time Game Engine (Verilog)

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Featured%20(405%2B%20Likes)-0077B5?style=flat&logo=linkedin)](LINK_TO_YOUR_POST_HERE)
![Verilog](https://img.shields.io/badge/language-Verilog-blue)
![Hardware](https://img.shields.io/badge/hardware-Altera%20DE1--SoC-red)

A bare-metal game engine implemented entirely in **Verilog HDL** on the Altera DE1-SoC FPGA. Unlike software-based games running on an Operating System, this project runs directly on hardware logic, demonstrating **custom driver development**, **real-time concurrency**, and **memory-mapped I/O**.

---

## 📸 Live Demo
*(See the hardware in action)*

### VGA Output & Board View
<table>
  <tr>
    <th width="50%">VGA Monitor View</th>
    <th width="50%">FPGA Board View</th>
  </tr>
  <tr>
    <td><img src="gif/flappy.GIF" width="100%"></td>
    <td><img src="gif/score.GIF" width="100%"></td>
  </tr>
</table>

### Game States
<table>
  <tr>
    <th width="33%">Start Screen</th>
    <th width="33%">Gameplay</th>
    <th width="33%">Game Over</th>
  </tr>
  <tr>
    <td><img src="gif/start_screen.png" width="100%"></td>
    <td><img src="gif/play_screen.png" width="100%"></td>
    <td><img src="gif/gameover_screen.png" width="100%"></td>
  </tr>
</table>

---

## ⚡ Technical Overview

This project was engineered to operate without a CPU or Operating System. Every pixel, collision check, and game state update is handled by custom digital logic circuits running at 50MHz.

**Key Engineering Achievements:**
* **Bare-Metal Architecture:** managed memory-mapped I/O and low-level peripheral drivers directly in hardware.
* **Custom VGA Driver:** Engineered a video controller and pixel clock divider to manually generate H-Sync/V-Sync signals for 60Hz artifact-free rendering.
* **Deterministic Logic:** Designed a Finite State Machine (FSM) to synchronize game state with **single-clock-cycle** response times.
* **Hardware Efficiency:** Optimized binary memory layout to fit sprite data and collision logic within limited FPGA block RAM resources.

## 🏗 System Architecture
The system follows a modular hardware architecture, simulating a standard "Model-View-Controller" (MVC) pattern at the circuit level.

| Module | Functionality (Hardware Logic) |
| :--- | :--- |
| **Top Module** | Acts as the system root, synchronizing the 50MHz clock and instantiating sub-modules. |
| **VGA Controller** | Drives the 640x480 display timing and pixel data stream. |
| **Game Engine** | Physics logic calculating vector-based movement and collision detection in real-time. |
| **LFSR Randomizer** | Linear Feedback Shift Register used to generate pseudo-random pipe heights (Hardware RNG). |
| **Hex Driver** | Multiplexes score data to the 7-segment displays for the "Rolling Score" animation. |

## 🧠 Finite State Machine (FSM)
The game core is a deterministic 3-state Moore Machine:
1.  **START (00):** System Idle. Waits for asynchronous user input (Spacebar) to trigger the reset sequence.
2.  **PLAY (01):** Active State. Enables the physics clock. Updates (x,y) coordinates of entities and checks for AABB (Axis-Aligned Bounding Box) collisions.
3.  **GAME_OVER (02):** Halt State. Freezes coordinates, compares the score against the register-stored High Score, and triggers the rolling display routine.

## 🚀 How to Run
Since the project is synthesized for the Cyclone V, you can load it directly or recompile from source.

### Option A: Flash the Bitstream (Fastest)
1.  Connect the DE1-SoC board via USB-Blaster.
2.  Open **Quartus Prime Programmer**.
3.  Select `output_files/final_flappy.sof`.
4.  Click **Start** to program the FPGA.

### Option B: Compile from Source
1.  Open the project (`.qpf` file) in Quartus Prime.
2.  Ensure pin assignments match the DE1-SoC standard.
3.  Run **Analysis & Synthesis** followed by the **Fitter**.
4.  Generate the bitstream and flash.

## 🕹 Controls

| Key | Action |
| :--- | :--- |
| **Spacebar** | **Start Game** (from Start Screen) or **Restart** (from Game Over) |
| **Up Arrow** | Move Bird **Up** |
| **Down Arrow** | Move Bird **Down** |
| **KEY[0]** | **Hardware Reset** (Active Low) |