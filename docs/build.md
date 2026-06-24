# Sintese e implementacao

O projeto e descrito em Verilog e tem como alvo uma FPGA Xilinx, com fluxo em
Vivado. Os ficheiros de projeto do Vivado e as diretorias geradas nao sao
versionados (ver `.gitignore`).

## Dependencias de IP

O design instancia IP cores da Xilinx que devem ser gerados no Vivado com os nomes
exatos abaixo, para coincidir com as instancias no codigo:

| IP core         | Usado por                     | Funcao                                  |
|-----------------|-------------------------------|-----------------------------------------|
| clk_wiz_0       | `rtl/top/soc_top.v`           | Gerador de clock, 125 MHz para 50 MHz   |
| blk_mem_gen_0   | `rtl/memory/ramh.v`, `raml.v` | Block RAM de 8 bits, dois portos        |
| dist_mem_gen_0  | `rtl/core/registerfile.v`     | Memoria distribuida, banco de registos  |

Parametros a respeitar na geracao:

- `clk_wiz_0`: entrada de 125 MHz, saida de 50 MHz, com sinal `locked`.
- `blk_mem_gen_0`: RAM true dual port, palavras de 8 bits, endereco de 9 bits
  (512 posicoes), portos com os sinais usados em `ramh`/`raml`
  (`addra`, `dina`, `douta`, `ena`, `wea`, `rsta`, e equivalentes do porto B).
- `dist_mem_gen_0`: RAM distribuida simple dual port, palavras de 16 bits, endereco
  de 4 bits (16 registos), com porto de leitura adicional (`dpra`, `dpo`).

## Passos no Vivado

1. Criar um projeto novo para a board ou device alvo.
2. Adicionar como design sources todos os ficheiros em `rtl/` (top, core, memory,
   peripherals).
3. Gerar os tres IP cores listados acima com os nomes e parametros indicados.
4. Definir `soc_top` como modulo de topo.
5. Criar o ficheiro de constraints (XDC) e mapear os pinos: `sysclk`, `sw[3:0]`,
   `btn[3:0]`, `led[3:0]`, `pwm_o`, `uart_tx`, `uart_rx`.
6. Sintetizar, implementar e gerar o bitstream.

## Ordem de hierarquia

Verilog resolve os modulos por nome durante a elaboracao, pelo que a localizacao dos
ficheiros nas subdiretorias de `rtl/` nao afeta a sintese, desde que todos sejam
adicionados ao projeto. O modulo de topo e `soc_top`.
