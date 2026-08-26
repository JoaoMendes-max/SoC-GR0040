# Memory Map

The address space is 16 bits. Bit 15 of the data address (`d_ad[15]`) distinguishes
two spaces:

- `d_ad[15] = 0`: internal memory (code and data RAM).
- `d_ad[15] = 1`: I/O space (peripherals and interrupt controller).

## Internal Memory

The RAM is implemented in two Block RAMs, one per byte (`ramh` for the high byte,
`raml` for the low byte), addressed by `addr[9:1]`. This gives 512 words of 16 bits,
or 1024 bytes, in the range:

| Range           | Content                                         |
|-----------------|--------------------------------------------------|
| 0x0000 - 0x03FF | Code and data RAM (512 16-bit words)             |

Relevant fixed points:

- `0x0000`: interrupt return target (`RETI`).
- `0x0020`: PC reset address (`i_ad_rst`).
- `0x03FE`: stack top on reset (initial SP); stack grows downward.

The separation into two bytes allows word accesses (LW/SW) and byte accesses (LB/SB).
In byte accesses, bit 0 of the address selects the high or low byte of the word.

## I/O Space

When `d_ad[15] = 1`, the peripheral is selected by `d_ad[11:8]`. Each peripheral
occupies a block of 256 bytes. The register address within the peripheral comes from
the low bits of the address (`d_ad[7:0]`).

| Base    | Select   | Peripheral                 | Documentation                    |
|---------|----------|----------------------------|----------------------------------|
| 0x8000  | sel[0]   | Timer                      | [peripherals.md](peripherals.md) |
| 0x8100  | sel[1]   | Parallel I/O (pario)       | [peripherals.md](peripherals.md) |
| 0x8200  | sel[2]   | PWM                        | [peripherals.md](peripherals.md) |
| 0x8300  | sel[3]   | NVIC (interrupt priorities)| [interrupts.md](interrupts.md)   |
| 0x8400  | sel[4]   | UART                       | [peripherals.md](peripherals.md) |

Notes:

- The `0x8300` region is decoded directly by the interrupt logic
  (`d_ad[15:8] == 0x83`) and contains the NVIC priority registers, instead of a
  peripheral instantiated on the bus.
- Selects `sel[5]`, `sel[6]` and `sel[7]` (bases `0x8500`, `0x8600`, `0x8700`)
  have no associated peripherals in this configuration.

## Wait States

The `rdy` signal controls wait cycles:
