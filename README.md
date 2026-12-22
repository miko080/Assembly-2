# Assignment 2: Register and Memory Operations Analyzer

## A. Project Overview

This is an x86-64 NASM assembly program (`src/assignment-2.asm`) built and debugged in **SASM**.  
The program demonstrates four core topics directly on the CPU:
1. General-purpose and special-purpose registers, plus sub-register overlap (`RAX`/`EAX`/`AX`/`AH`/`AL`).
2. Register, immediate, and memory addressing modes on a 64-bit array (`numbers`).
3. Arithmetic processor flags (`ZF`, `CF`, `SF`, `OF`) in `RFLAGS`.
4. 8-bit bitwise operations (`AND`, `OR`, `XOR`, `NOT`) with results saved in `.bss`.

---

## B. Register Organization

### General-Purpose Registers & Sizes
x86-64 registers (`RAX`, `RBX`, `RCX`, `RDX`) overlap physically:
- **64-bit:** `RAX`, `RBX`, `RCX`, `RDX`
- **32-bit:** `EAX`, `EBX`, `ECX`, `EDX`
- **16-bit:** `AX`, `BX`, `CX`, `DX`
- **8-bit:** `AH`/`AL`, `BH`/`BL`, `CH`/`CL`, `DH`/`DL`

| Instruction | Resulting `RAX` | What changed |
| :--- | :--- | :--- |
| `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | Full 64-bit load |
| `mov al, 0x55` | `0x123456789ABCDE55` | Low 8 bits (`AL`) changed; upper 56 bits kept |
| `mov ax, 0x1122` | `0x123456789ABC1122` | Low 16 bits (`AX`) changed; upper 48 bits kept |
| `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | Low 32 bits (`EAX`) changed; **upper 32 bits cleared to 0** |

**Why writing to `EAX` clears the upper 32 bits of `RAX`:**  
In x86-64, any 32-bit write zero-extends to 64 bits so the CPU does not depend on old upper-half values, which improves out-of-order execution speed.

### Special-Purpose & Segment Registers

| Register | Type | Purpose |
| :--- | :--- | :--- |
| `RIP` | Special | Instruction Pointer — address of the next instruction |
| `RFLAGS` | Special | Processor status flags (`ZF`, `CF`, `SF`, `OF`, etc.) |
| `RSP` | Special | Stack Pointer — top of the stack |
| `RBP` | Special | Base Pointer — current stack frame base |
| `CS`, `DS`, `SS`, `ES` | Segment | Code, Data, Stack, Extra segments (managed by OS in 64-bit flat mode; not modified) |

- **How `RIP` changes:** After each instruction, `RIP` increases by that instruction's byte size (e.g., `0x40150a` → `0x401514` → `0x401516` → `0x40151a`).

### SASM Screenshots (Registers)
![Initial State](docs/screenshots/01_initial_special_registers.jpg)
![Task 1 Load](docs/screenshots/02_task1_register_assignment.jpg)
![RAX Initial](docs/screenshots/03_rax_initial.jpg)
![RAX After AL](docs/screenshots/04_rax_after_al.jpg)
![RAX After AX](docs/screenshots/05_rax_after_ax.jpg)
![RAX After EAX](docs/screenshots/06_rax_after_eax.jpg)

---

## C. Addressing Modes

### Register & Immediate Addressing
Format in NASM: `mov destination, source`.
- `mov rax, rbx` — **Register** (`dest = rax`, `src = rbx`): copies value from register `RBX` (`250`).
- `mov rcx, 100` — **Immediate** (`dest = rcx`, `src = 100`): loads constant `100` from the instruction.
- `mov rdx, 0x1234` — **Immediate** (`dest = rdx`, `src = 0x1234`): loads constant `0x1234`.
- **Difference:** Register operands hold mutable values in the CPU; immediate operands are fixed constants and can only be sources.

### Memory Addressing (`numbers dq 10, 20, 30, 40, 50`)
Effective address formula: `base + index * scale + displacement`.
- **Base (`rbx`):** start address of `numbers` (loaded with `lea rbx, [numbers]`).
- **Index (`rcx`):** element number (`0, 1, 2, ...`).
- **Scale (`8`):** size of each `dq` element in bytes (64 bits = 8 bytes).
- **Displacement (`8`, `32`):** constant byte offset.

| Mode | Instruction | Address | Value | Saved in |
| :--- | :--- | :--- | :---: | :--- |
| Direct | `mov rax, [numbers]` | `numbers + 0` | `10` | `res_direct` |
| Register Indirect | `mov rax, [rbx]` | `rbx + 0` | `10` | `res_indirect` |
| Based-Indexed | `mov rax, [rbx + rcx*8]` (`rcx=2`) | `rbx + 16` | `30` | `res_based_idx` |
| Base + Displacement | `mov rax, [rbx + 8]` | `rbx + 8` | `20` | `res_elem1` |
| Base + Index×Scale + Disp | `mov rax, [rbx + rcx*8 + 8]` (`rcx=1`) | `rbx + 16` | `30` | `res_elem2` |
| Base + Displacement | `mov rax, [rbx + 32]` | `rbx + 32` | `50` | `res_elem4` |

### SASM Screenshot (Memory)
![Memory Addressing](docs/screenshots/07_memory_addressing.jpg)

---

## D. Processor Flags

- **`ZF` (Zero Flag):** `1` if result is `0`.
- **`CF` (Carry Flag):** `1` on unsigned carry or borrow.
- **`SF` (Sign Flag):** equals the most significant bit (MSB) of the result (`1` = negative).
- **`OF` (Overflow Flag):** `1` on signed arithmetic overflow.

| Operation | Result | ZF | CF | SF | OF | Reason |
| :--- | :--- | :-: | :-: | :-: | :-: | :--- |
| `25 - 25` (64-bit) | `0` | 1 | 0 | 0 | 0 | Result is zero (`ZF=1`) |
| `3 - 5` (16-bit) | `0xFFFE` (`-2`) | 0 | 1 | 1 | 0 | Unsigned borrow (`CF=1`), MSB is 1 (`SF=1`) |
| `127 + 1` (8-bit) | `0x80` (`-128`) | 0 | 0 | 1 | 1 | Max signed 8-bit (`+127`) wraps to `-128` (`OF=1`, `SF=1`) |

- **Signed overflow (`OF`) vs. Unsigned carry (`CF`):** `CF` checks unsigned range (`0..255` in 8 bits, so `127 + 1 = 128` fits → `CF = 0`). `OF` checks signed range (`-128..+127` in 8 bits, so `127 + 1` overflows → `OF = 1`).

### SASM Screenshots (`RFLAGS`)
![ZF Flag](docs/screenshots/08_flags_zf.jpg)
![CF and SF Flags](docs/screenshots/09_flags_cf_sf.jpg)
![OF Flag](docs/screenshots/10_flags_of.jpg)

---

## E. Bitwise Operations

Operands: `bit_a = 0x3C` (`0011 1100`), `bit_b = 0x0F` (`0000 1111`), executed in 8-bit `AL`.

| Operation | Operand A | Operand B | Result (Hex) | Result (8-bit Binary) | Rule |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `AND` | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x0C` | `0000 1100` | `1` only if both bits are `1` (bits 2, 3) |
| `OR` | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x3F` | `0011 1111` | `1` if at least one bit is `1` (bits 0–5) |
| `XOR` | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x33` | `0011 0011` | `1` if bits differ (bits 0, 1, 4, 5) |
| `NOT` | `0x3C` (`0011 1100`) | — | `0xC3` | `1100 0011` | Inverts every bit (`0` ↔ `1`) |

- **Why `NOT` does not change flags:** `NOT` is a pure bitwise inversion (one's complement) with no carry/overflow semantics, so x86-64 leaves `RFLAGS` untouched.

### SASM Screenshots (Bitwise)
![AND](docs/screenshots/11_bitwise_and.jpg)
![OR](docs/screenshots/12_bitwise_or.jpg)
![XOR](docs/screenshots/13_bitwise_xor.jpg)
![NOT](docs/screenshots/14_bitwise_not.jpg)

---

## F. Instructions to Compile and Run

- **Environment:** SASM IDE, NASM assembler, x86-64 mode, Intel syntax.
- **Source file:** `src/assignment-2.asm`
- **Steps:**
  1. Open SASM → **Settings → Build** → select **NASM** and **x64**.
  2. Open `src/assignment-2.asm` (`Ctrl+O`).
  3. Set breakpoints (`F8`) after key instructions.
  4. Press **F5** (Debug), open Registers (`Ctrl+R`) and Memory (`Ctrl+M`), and step with **F10**.

---

## G. Reflection

In this assignment, I learned how x86-64 registers (`RAX`, `EAX`, `AX`, `AL`) share the same bits and why writing to `EAX` clears the upper 32 bits of `RAX`. Working with the `numbers` array showed how the CPU calculates memory addresses with `base + index * scale + displacement` and why arrays start at index 0.

Testing `ZF`, `CF`, `SF`, and `OF` in SASM made the difference between unsigned carry and signed overflow clear, and the bitwise instructions (`AND`, `OR`, `XOR`, `NOT`) showed how individual bits are masked, set, toggled, and inverted. My main difficulty at first was thinking the highlighted line in SASM had already executed, when it is actually the next instruction to run.

---

### AI Usage Note
AI was used only to fix grammatical mistakes and format this `README.md` file cleanly.
