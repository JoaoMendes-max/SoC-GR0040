# Peripherals

All peripherals share the on-chip bus and use `ctrl_dec` to unpack control signals.
Each peripheral asserts `rdy = sel`, that is, responds without additional wait
cycles when selected. The addresses below assume the bases defined in
[memory-map.md](memory-map.md).

## Timer (base 0x8000)

16-bit timer with prescaler and interrupt generation. The peripheral sources are in
`rtl/peripherals/timer.v`.

| Address | Register   | Access | Description                                        |
|---------|------------|--------|---------------------------------------------------|
| 0x8000  | CONTROL    | R/W    | Bit 0 int_en, bit 1 timer, bit 2 enable           |
| 0x8002  | INT_REQ    | R/W    | Bit 0 interrupt request; write clears the request |
| 0x8004  | RELOAD     | R/W    | Reload value after overflow (16 bits)             |
| 0x8006  | COUNTER    | R/W    | Current counter (16 bits), writable               |
| 0x8008  | PRESCALER  | R/W    | Prescaler divisor (16 bits)                       |

Behavior:

- The `enable` bit activates counting. The `timer` bit selects between counting by
  input level (continuous mode) or by input edge.
- The prescaler generates a tick for every `PRESCALER + 1` clock cycles. The reset
  value is 49999, which gives one tick per millisecond at 50 MHz.
- When the counter overflows and `int_en` is active, `INT_REQ` is asserted and the
  counter reloads with `RELOAD`. Writing to `INT_REQ` clears the request.
- On reset, `CONTROL` has `enable = 0`, `timer = 1`, `int_en = 1`.

## Parallel I/O, pario (base 0x8100)

8-bit input and 8-bit output parallel port. Source in `rtl/peripherals/pario.v`.

| Address | Register | Access | Description                                |
|---------|----------|--------|-------------------------------------------|
| 0x8100  | PORT     | R/W    | Read: inputs; write: outputs (8 bits)     |

In the SoC, inputs come from `{btn[3:0], sw[3:0]}` and the 4 low bits of outputs go
to the LEDs (see [architecture.md](architecture.md)).

## PWM (base 0x8200)

PWM generator with configurable duty cycle and period. Source in
`rtl/peripherals/pwm.v`.

| Address | Register | Access | Description                           |
|---------|----------|--------|---------------------------------------|
| 0x8200  | DUTY     | R/W    | Pulse width (16 bits)                |
| 0x8202  | PERIOD   | R/W    | Cycle period (16 bits)               |
| 0x8204  | CONTROL  | R/W    | Bit 0 enable                          |

Behavior:

- An internal counter runs from 0 to `PERIOD` while `enable` is active.
- The `pwm_o` output is 1 while the counter is less than `DUTY`.
- On reset: `DUTY = 2`, `PERIOD = 4`, `enable = 0`.

## UART (base 0x8400)

Asynchronous UART with baud rate generator, transmit and receive state machines.
Sources in `rtl/peripherals/uart/`.

| Address | Register | Access | Description                                                      |
|---------|----------|--------|------------------------------------------------------------------|
| 0x8400  | TX_DATA  | W      | Write initiates transmission of a byte (if not busy)             |
| 0x8402  | RX_DATA  | R      | Received byte; reading clears receive status flags               |
| 0x8404  | STATUS   | R      | Bit 0 tx_busy, bit 1 rx_ready, bit 2 overrun, bit 3 frame_error  |
| 0x8406  | CONTROL  | R/W    | Bit 0 uart_en, bit 1 tx_int_en, bit 2 rx_int_en                 |
| 0x8408  | BAUD_DIV | R/W    | Baud rate generator divisor (16 bits)                            |

Behavior:

- Transmission starts when writing to `TX_DATA`, provided the UART is active and the
  TX machine is not busy.
- Reception stores the byte in `RX_DATA` and asserts `rx_ready`. If a new byte arrives
  before reading, the `overrun` bit is asserted.
- Reading `RX_DATA` clears the `rx_ready`, `overrun` and `frame_error` flags.
- The baud rate generator produces a tick for every `BAUD_DIV` clock cycles. On reset,
  `uart_en = 1` and `BAUD_DIV = 325`.
- An interrupt is asserted on transmission completion (with `tx_int_en`) or on byte
  received (with `rx_int_en`).
