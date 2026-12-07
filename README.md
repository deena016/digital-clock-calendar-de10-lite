# BCD Digital Clock & Century Calendar (DE10-Lite FPGA)

This repository contains the modular Verilog HDL design, Quartus Prime project files, and hardware verification details for **Lab 4**, implementing a cascading Binary-Coded Decimal (BCD) 24-hour digital clock and century calendar on the Terasic **DE10-Lite** FPGA board.

## Project Overview

The system builds progressively from a single reusable counter module into a full clock and calendar array:

### 1. Prototype Binary & BCD Event Counter (`ClockCal`)
- **Debounced Manual Clock:** Uses RS-NAND latch logic (`DCLK` / `NCLK`) triggered by `KEY[1]` with a counter delay (`CRES`), alongside `KEY[0]` as an active-high manual reset.
- **Two-Phase Register Update:** Computes the next count (`TV`) on the rising edge and updates the current count (`CV`) on the falling edge.
- **BCD Conversion:** Adapts an 8-bit prototype counter (`Vmax` via `SW[7:0]`, rollover pulse `NStep`) to count in BCD so each decimal nibble drives a seven-segment decoder cleanly.

### 2. 24-Hour Day Clock (`HH:MM:SS`)
- Cascades three `ClockCal` BCD counters for **seconds (`00–59`)**, **minutes (`00–59`)**, and **hours (`00–23`)** linked by carry/step pulses (`MinStep`, `HRStep`).
- Displays `HH:MM:SS` across `HEX5`–`HEX0` and routes step/carry flags to `LEDR[2:0]`.

### 3. Variable-Speed Clock Divider
- Divides the onboard 50 MHz clock (`MAX10_CLK1_50`) using `SCLK` and `SMAX` registers.
- `SW[7:6]` selects divider rates (`1 Hz`, `100 Hz`, `10 kHz`, `1 MHz`) to accelerate rollover testing, while `SW[8]` selects between the automatic clock (`ACLK`) and manual debounced clock (`DCLK`).

### 4. Century Calendar (`YY:MM:DD`) & Leap-Year Logic
- Cascades three additional `ClockCal` stages for **days**, **months (`01–12`)**, and **years (`00–99`)**.
- `SW[9]` multiplexes `HEX5`–`HEX0` between the day clock (`HR:MIN:SEC`) and the calendar (`YR:MON:DAY`).
- Combinational `DayMax` logic dynamically sets month lengths (`28`, `29`, `30`, or `31` days) and detects leap years every 4 years to adjust February to 29 days.

## Tools & Hardware
- **HDL:** Verilog
- **Toolchain:** Intel/Altera Quartus Prime Lite Edition & Terasic System Builder
- **Target Board:** Terasic DE10-Lite (MAX 10 FPGA)

## Verification
- **Hardware Testing:** Verified on the DE10-Lite board across manual clock steps and accelerated divider speeds, confirming second/minute/hour rollovers, month-length transitions, and leap-year behavior (`Feb 28` vs. `Feb 29`).
