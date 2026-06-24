# Mapa de memoria

O espaco de enderecamento e de 16 bits. O bit 15 do endereco de dados (`d_ad[15]`)
distingue dois espacos:

- `d_ad[15] = 0`: memoria interna (RAM de codigo e dados).
- `d_ad[15] = 1`: espaco de I/O (perifericos e controlador de interrupcoes).

## Memoria interna

A RAM e implementada em dois Block RAM, um por byte (`ramh` para o byte alto, `raml`
para o byte baixo), endercados por `addr[9:1]`. Isto da 512 palavras de 16 bits,
ou seja 1024 bytes, na gama:

| Gama            | Conteudo                                            |
|-----------------|-----------------------------------------------------|
| 0x0000 - 0x03FF | RAM de codigo e dados (512 palavras de 16 bits)     |

Pontos fixos relevantes:

- `0x0000`: alvo de retorno de interrupcao (`RETI`).
- `0x0020`: endereco de reset do PC (`i_ad_rst`).
- `0x03FE`: topo da stack no reset (SP inicial); a stack cresce para baixo.

A separacao em dois bytes permite acessos word (LW/SW) e byte (LB/SB). Em acessos
byte, o bit 0 do endereco seleciona o byte alto ou baixo da palavra.

## Espaco de I/O

Quando `d_ad[15] = 1`, o periferico e selecionado por `d_ad[11:8]`. Cada periferico
ocupa um bloco de 256 bytes. O endereco de registo dentro do periferico vem dos bits
baixos do endereco (`d_ad[7:0]`).

| Base    | Select   | Periferico                 | Documentacao                         |
|---------|----------|----------------------------|--------------------------------------|
| 0x8000  | sel[0]   | Timer                      | [peripherals.md](peripherals.md)     |
| 0x8100  | sel[1]   | I/O paralela (pario)       | [peripherals.md](peripherals.md)     |
| 0x8200  | sel[2]   | PWM                        | [peripherals.md](peripherals.md)     |
| 0x8300  | sel[3]   | NVIC (prioridades de int.) | [interrupts.md](interrupts.md)       |
| 0x8400  | sel[4]   | UART                       | [peripherals.md](peripherals.md)     |

Notas:

- A regiao `0x8300` e descodificada diretamente pela logica de interrupcoes
  (`d_ad[15:8] == 0x83`) e contem os registos de prioridade do NVIC, em vez de um
  periferico instanciado no barramento.
- Os selects `sel[5]`, `sel[6]` e `sel[7]` (bases `0x8500`, `0x8600`, `0x8700`) nao
  tem perifericos associados nesta configuracao.

## Wait states

O sinal `rdy` controla os ciclos de espera:

- Acessos a RAM introduzem um ciclo de espera no load, ate os dados saidos do Block
  RAM estarem disponiveis.
- Acessos a I/O esperam pelo `rdy` do periferico selecionado, agregado em `io_rdy`.
- Acessos a regiao do NVIC completam sem espera adicional.
