# Perifericos

Todos os perifericos partilham o barramento on-chip e usam o `ctrl_dec` para
desempacotar os sinais de controlo. Cada periferico afirma `rdy = sel`, ou seja,
responde sem ciclos de espera adicionais quando selecionado. Os enderecos abaixo
assumem as bases definidas em [memory-map.md](memory-map.md).

## Timer (base 0x8000)

Timer de 16 bits com prescaler e geracao de interrupcao. As fontes do periferico
estao em `rtl/peripherals/timer.v`.

| Endereco | Registo    | Acesso | Descricao                                          |
|----------|------------|--------|----------------------------------------------------|
| 0x8000   | CONTROL    | R/W    | Bit 0 int_en, bit 1 timer, bit 2 enable            |
| 0x8002   | INT_REQ    | R/W    | Bit 0 pedido de interrupcao; escrita limpa o pedido|
| 0x8004   | RELOAD     | R/W    | Valor de recarga apos overflow (16 bits)           |
| 0x8006   | COUNTER    | R/W    | Contador atual (16 bits), escrevivel               |
| 0x8008   | PRESCALER  | R/W    | Divisor do prescaler (16 bits)                     |

Comportamento:

- O bit `enable` ativa a contagem. O bit `timer` seleciona entre contar pelo nivel
  da entrada (modo continuo) ou por flanco da entrada.
- O prescaler gera um tick a cada `PRESCALER + 1` ciclos de clock. O valor de reset e
  49999, o que da um tick por milissegundo a 50 MHz.
- Quando o contador transborda e `int_en` esta ativo, `INT_REQ` e afirmado e o
  contador recarrega com `RELOAD`. A escrita em `INT_REQ` limpa o pedido.
- No reset, `CONTROL` fica com `enable = 0`, `timer = 1`, `int_en = 1`.

## I/O paralela, pario (base 0x8100)

Porta paralela de 8 bits de entrada e 8 bits de saida. Fonte em
`rtl/peripherals/pario.v`.

| Endereco | Registo | Acesso | Descricao                                   |
|----------|---------|--------|---------------------------------------------|
| 0x8100   | PORT    | R/W    | Leitura: entradas; escrita: saidas (8 bits) |

No SoC, as entradas vem de `{btn[3:0], sw[3:0]}` e os 4 bits baixos das saidas vao
para os LEDs (ver [architecture.md](architecture.md)).

## PWM (base 0x8200)

Gerador PWM com duty e periodo configuraveis. Fonte em `rtl/peripherals/pwm.v`.

| Endereco | Registo  | Acesso | Descricao                                  |
|----------|----------|--------|--------------------------------------------|
| 0x8200   | DUTY     | R/W    | Largura do pulso (16 bits)                  |
| 0x8202   | PERIOD   | R/W    | Periodo do ciclo (16 bits)                  |
| 0x8204   | CONTROL  | R/W    | Bit 0 enable                                |

Comportamento:

- Um contador interno corre de 0 ate `PERIOD` enquanto `enable` estiver ativo.
- A saida `pwm_o` esta a 1 enquanto o contador for menor que `DUTY`.
- No reset: `DUTY = 2`, `PERIOD = 4`, `enable = 0`.

## UART (base 0x8400)

UART assincrona com gerador de baudrate, maquina de transmissao e maquina de
rececao. Fontes em `rtl/peripherals/uart/`.

| Endereco | Registo  | Acesso | Descricao                                                    |
|----------|----------|--------|--------------------------------------------------------------|
| 0x8400   | TX_DATA  | W      | Escrita inicia a transmissao de um byte (se nao ocupado)      |
| 0x8402   | RX_DATA  | R      | Byte recebido; a leitura limpa as flags de estado de rececao  |
| 0x8404   | STATUS   | R      | Bit 0 tx_busy, bit 1 rx_ready, bit 2 overrun, bit 3 frame err |
| 0x8406   | CONTROL  | R/W    | Bit 0 uart_en, bit 1 tx_int_en, bit 2 rx_int_en               |
| 0x8408   | BAUD_DIV | R/W    | Divisor do gerador de baudrate (16 bits)                      |

Comportamento:

- A transmissao arranca ao escrever em `TX_DATA`, desde que a UART esteja ativa e a
  maquina de TX nao esteja ocupada.
- A rececao guarda o byte em `RX_DATA` e afirma `rx_ready`. Se um novo byte chegar
  antes da leitura, o bit `overrun` e afirmado.
- A leitura de `RX_DATA` limpa as flags `rx_ready`, `overrun` e `frame_error`.
- O gerador de baudrate produz um tick a cada `BAUD_DIV` ciclos de clock. No reset,
  `uart_en = 1` e `BAUD_DIV = 325`.
- A interrupcao e afirmada por fim de transmissao (com `tx_int_en`) ou por byte
  recebido (com `rx_int_en`).
