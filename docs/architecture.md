# Architecture

This document describes the module hierarchy and data flow of the SoC-GR0040.

## Module Hierarchy

```
soc_top                      FPGA wrapper
  clk_wiz_0                  Clock generator (125 MHz -> 50 MHz)
  soc                        SoC integration
    gr0041                   CPU with interrupt logic
      int_controller         Priority arbitration (NVIC)
      gr0040                 Processor core
        control_unit         Decoding and control signals
        datapath             PC, SP, ALU, register file, immediates
          registerfile       Bank of 16 16-bit registers
          addsub             Adder/subtractor
    ramh                     High byte of RAM
    raml                     Low byte of RAM
    ctrl_enc                 Bus control encoder
    timer                    Timer peripheral
    pario                    Parallel I/O peripheral
    pwm                      PWM peripheral
    uart                     UART peripheral
      baudrate_gen
      uart_tx
      uart_rx
```

## FPGA Top (soc_top)

The `soc_top` module adapts the SoC to the board:

- Receives `sysclk` at 125 MHz and generates `clk_50M` through the `clk_wiz_0` IP.
- Generates system reset: `rst = btn[0] | ~locked`, active while the PLL is not
  stable or while button 0 is pressed.
- Maps physical pins: `par_i = {btn[3:0], sw[3:0]}` for parallel input and
  the 4 low bits of `par_o` to the LEDs.
- Connects `pwm_o`, `uart_tx` and `uart_rx` to the corresponding pins.

## Integration (soc)

The `soc` module connects the processor, memory and peripherals:

- Instantiates `gr0041` with the code reset vector at `0x0020`.
- Code and data memory in two Block RAMs (`ramh` and `raml`), one per byte,
  to support word and byte accesses within the same word.
- Generates wait states through the `rdy` signal, distinguishing RAM accesses from
  I/O accesses (selected by `d_ad[15]`).
- Encodes control signals on the on-chip bus with `ctrl_enc`, which also produces
  the select vector `sel` from `d_ad[11:8]`.
- Collects `rdy` signals from peripherals and interrupt requests in the
  `int_req_vector`.

## Processor Core (gr0040)

The core follows a classic organization of control unit plus datapath:

- The `control_unit` decodes the instruction in `insn[15:12]` (opcode) and generates
  all control signals: register file write, ALU operand selection, memory access type,
  flags update, PC control and branches.
