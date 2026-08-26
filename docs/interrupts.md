# Interrupts

Interrupt support is divided between the priority controller
(`rtl/core/int_controller.v`) and the acceptance, preemption and nesting logic in
the processor wrapper (`rtl/core/gr0041.v`).

## Overview

- 8 interrupt sources, indexed from 0 to 7 in `int_req_vector`.
- 4 priority levels, encoded in 2 bits. The value 0 is the highest priority
  and the value 3 is the lowest.
- Combinational arbitration: among active requests, the one with the highest priority wins.
- Preemptive nesting: an interrupt of higher priority can interrupt the current
  handler, up to a depth of 4 levels, managed by a priority stack.

## Priority Controller (NVIC)

The `int_controller` maintains a priority register per source (8 entries of 2 bits).
The arbitration scans active sources and selects the one with the lowest priority value,
producing:

- `int_req`: there is at least one active request.
- `int_req_id`: index of the winning source.
- `winning_prio`: priority of the winning source.

Default priorities on reset:

| Source | Priority         |
|--------|------------------|
| 0      | 0 (highest)      |
| 1      | 1                |
| 2      | 2                |
| 3 to 7 | 3 (lowest)       |

Priorities are reconfigurable by software by writing to the NVIC region at
`0x8300`: the source index comes from `d_ad[3:1]` and the new priority value from
the 2 low bits of the written data.

## Acceptance, Preemption and Nesting

The logic in `gr0041` controls when an interrupt is accepted:

- Detects the request edge and maintains a pending bit.
- An interrupt is only accepted when interrupts are enabled, there is no other
  interrupt being served at the same instant, and either there is no active handler
  or the new request has higher priority than the running handler (preemption).
- On entry, the current priority is pushed onto the priority stack and the new
  handler's priority becomes current.
- On return (`RETI`, which takes the instruction address to `0x0000`), the previous
  priority is restored from the stack. When the stack empties, the state returns to
  no active interrupt.

The identifier of the winning source is propagated to the datapath as an input vector
to the handler, directing execution flow to the corresponding service routine.

## Connections in the SoC

In `rtl/top/soc.v`, the sources of `int_req_vector` are connected as follows:

- Bit 0: UART.
- Bit 2: Timer.
- Remaining bits: unused in this configuration.
