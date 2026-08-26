# SoC-GR0040

16-bit System-on-Chip described in Verilog, built around the GR0040 processor.
The project integrates the processor core, internal memory, an interrupt controller
with priorities and a set of peripherals (timer, parallel I/O, PWM and UART),
connected by an on-chip bus. The target implementation is a Xilinx FPGA, with
synthesis and implementation in Vivado.

Academic project developed by Group 6 within the System-on-Chip course unit.

## Features

- GR0040 16-bit processor, load/store architecture, no pipeline (multi-cycle).
- 16 registers of 16 bits, with dedicated stack pointer and stack operations (PUSH/POP).
- Custom instruction set with ALU, word and byte memory accesses, conditional jumps
  and 12-bit immediate prefix.
- Interrupt controller (NVIC) with 8 sources, 4 configurable priority levels
  and preemptive nesting up to 4 levels.
- Memory-mapped peripherals: timer, parallel I/O, PWM and UART.
- On-chip bus with control encoding/decoding and wait states.

## Repository Structure

```
rtl/
  top/            SoC top and FPGA wrapper
    soc_top.v       Board wrapper: clock (clk_wiz), reset, physical pins
    soc.v           SoC integration: CPU + memory + peripherals + bus
  core/           Processor and interrupts
    gr0041.v        Processor core wrapper with interrupt logic and priority stack
    gr0040.v        Processor core
    control_unit.v  Instruction decoding and control signal generation
    datapath.v      Datapath: PC, SP, ALU, register file, immediates
    registerfile.v  Register bank (dist_mem_gen_0)
    addsub.v        Adder/subtractor with carry
    int_controller.v Interrupt priority arbitration
  memory/         Internal memory
    ramh.v          High byte of RAM (blk_mem_gen_0)
    raml.v          Low byte of RAM (blk_mem_gen_0)
  peripherals/    Peripherals and bus
    bus/            Bus control encoder and decoder
    timer.v         Timer with prescaler and interrupt
    pario.v         Parallel I/O (switches, buttons, LEDs)
    pwm.v           PWM generator
    uart/           UART (TX, RX, baud rate generator)
docs/             Documentation
```

## Documentation

- [docs/architecture.md](docs/architecture.md): Overview of architecture and module hierarchy.
- [docs/isa.md](docs/isa.md): Instruction set, formats and encoding.
- [docs/memory-map.md](docs/memory-map.md): Memory map and I/O space.
