# Synthesis and Implementation

The project is described in Verilog and targets a Xilinx FPGA, with flow in
Vivado. The Vivado project files and generated directories are not versioned
(see `.gitignore`).

## IP Dependencies

The design instantiates Xilinx IP cores that must be generated in Vivado with the
exact names below to match the instances in the code:

| IP Core         | Used by                       | Function                                |
|-----------------|-------------------------------|-----------------------------------------|
| clk_wiz_0       | `rtl/top/soc_top.v`           | Clock generator, 125 MHz to 50 MHz      |
| blk_mem_gen_0   | `rtl/memory/ramh.v`, `raml.v` | 8-bit Block RAM, dual port              |
| dist_mem_gen_0  | `rtl/core/registerfile.v`     | Distributed Memory, register bank       |

Parameters to respect during generation:

- `clk_wiz_0`: input of 125 MHz, output of 50 MHz, with `locked` signal.
- `blk_mem_gen_0`: RAM true dual port, 8-bit words, 9-bit address
  (512 positions), ports with signals used in `ramh`/`raml`
  (`addra`, `dina`, `douta`, `ena`, `wea`, `rsta`, and equivalent signals of port B).
- `dist_mem_gen_0`: Distributed RAM simple dual port, 16-bit words, 4-bit address
  (16 registers), with additional read port (`dpra`, `dpo`).

## Steps in Vivado

1. Create a new project for the target board or device.
2. Add all files in `rtl/` as design sources (top, core, memory, peripherals).
3. Generate the three IP cores listed above with the indicated names and parameters.
4. Set `soc_top` as the top module.
5. Create the constraints file (XDC) and map the pins: `sysclk`, `sw[3:0]`,
   `btn[3:0]`, `led[3:0]`, `pwm_o`, `uart_tx`, `uart_rx`.
6. Synthesize, implement and generate the bitstream.

## Module Hierarchy Order

Verilog resolves modules by name during elaboration, so the location of the files
in the subdirectories of `rtl/` does not affect synthesis, as long as they are all
added to the project. The top module is `soc_top`.
