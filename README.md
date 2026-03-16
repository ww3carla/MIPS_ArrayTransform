# MIPS 32-bit Single-Cycle Processor – Array Transformation

This repository contains the **VHDL implementation of a 32-bit MIPS Single-Cycle processor** designed to execute a specific algorithm for automated processing of an array stored in memory.

The project demonstrates the core components of the MIPS architecture and how instructions are executed in a single clock cycle.

---

## Project Overview

The processor simulates the fundamental stages of a **MIPS single-cycle architecture**:

- Instruction Fetch
- Instruction Decode
- Execution
- Memory Access

The design includes a **Control Unit (UC)** capable of handling multiple instruction types including **R-type, I-type, and J-type instructions**.

The program stored in Instruction ROM processes a data array located in Data RAM.

---

## Implemented Algorithm

The processor performs an automatic transformation on elements stored in memory:

1. The processor iterates through an array stored in Data RAM.
2. Each element is compared with a predefined threshold value **X**.
3. If the element is **greater than X**, its value is **tripled**:

```
3 × element
```

4. Otherwise, the element is **divided by 2** using a **Logical Shift Right (SRL)** operation.

5. The transformed value is then **stored back in memory**.

---

## Technical Specifications

**Architecture**
- 32-bit MIPS Single-Cycle processor

**Data Path**
- 32-bit registers
- 32-bit ALU

**Supported Instructions**

Arithmetic  
- ADD  
- ADDI  
- SUB  

Logical  
- AND  
- ANDI  
- ORI  

Data Transfer  
- LW (Load Word)  
- SW (Store Word)  

Control Flow  
- BEQ (Branch if Equal)  
- BNE (Branch if Not Equal)  
- BGEZ (Branch if Greater or Equal to Zero)  
- J (Jump)

Shift / Compare  
- SRL (Shift Right Logical)  
- SLT (Set on Less Than)

---

## Hardware Interfacing

The design also includes components for FPGA debugging and hardware interaction:

- **Mono-Pulse Generator (MPG)** used for clock synchronization
- **Seven-Segment Display (SSD) driver** for displaying internal processor values during execution

These components allow monitoring the internal processor state during runtime.

---

## Hardware Debugging

The top-level entity **`test_env3`** allows observing different internal processor signals using FPGA board switches.

The following values can be monitored:

**Instruction Monitor**
- Displays the current 32-bit instruction being executed

**Register Monitor**
- Displays the contents of Read Data 1 and Read Data 2

**ALU Monitor**
- Shows the result of the current arithmetic or logical operation

**Memory Monitor**
- Displays the data being read from or written to RAM

---

## Purpose of the Project

This project was developed to demonstrate the implementation of a **MIPS single-cycle processor in VHDL**, including instruction decoding, control logic, data path execution, and hardware debugging capabilities on FPGA platforms.

---

## Author

Carla Bozintan
