# Instruction Set (ISA)

The GR0040 is a 16-bit, load/store processor with 16-bit instructions. This
description derives directly from the decoding in `rtl/core/control_unit.v` and
`rtl/core/datapath.v`.

## General Format

Each instruction is 16 bits. The opcode occupies the most significant bits:

| Bits   | Field | Description                                    |
|--------|-------|------------------------------------------------|
| 15:12  | op    | Opcode                                         |
| 11:8   | rd    | Destination register (or condition in branches)|
| 7:4    | rs    | Source register                                |
| 3:0    | imm   | 4-bit immediate or function field              |

The ALU function field is selected according to the format: in register-register
instructions `insn[3:0]` is used; in register-immediate instructions `insn[7:4]`
is used.

## Opcodes

| op (hex) | Mnemonic | Description                                        |
|----------|----------|----------------------------------------------------|  
| 0        | JAL      | Jump and link (saves return PC)                    |
| 1        | ADDI     | Add with immediate                                 |
| 2        | RR       | ALU register-register operation                    |
| 3        | RI       | ALU register-immediate operation                   |
| 4        | LW       | Load word                                          |
| 5        | LB       | Load byte                                          |
| 6        | SW       | Store word                                         |
| 7        | SB       | Store byte                                         |
| 8        | IMM      | 12-bit immediate prefix                            |
| 9        | Bx       | Conditional branch                                 |
| 15       | RETI     | Return from interrupt                              |

## ALU Functions

Applicable to RR and RI formats. The function code is 4 bits.

| fn | Mnemonic | Operation                                      |
|----|----------|------------------------------------------------|
| 0  | ADD      | Addition                                       |
| 1  | SUB      | Subtraction                                    |
| 2  | AND      | Logical AND                                    |
| 3  | XOR      | Exclusive OR                                   |
| 4  | ADC      | Add with carry                                 |
| 5  | SBC      | Subtract with borrow                           |
| 6  | CMP      | Compare (updates flags, does not write)        |
| 7  | SRL      | Logical shift right                            |
| 8  | SRA      | Arithmetic shift right                         |
| 9  | PUSH     | Push register onto stack                       |
| 10 | POP      | Pop from stack to register                     |

Notes:

- `CMP`, `PUSH` and `POP` do not write the result to the register file in the usual way:
  `CMP` only updates flags, `PUSH` writes to the stack and `POP` reads from the stack.
- `ADC` and `SBC` propagate the carry between operations, allowing arithmetic of
  greater precision than 16 bits.

## Conditional Branches
