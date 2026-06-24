# Arquitetura

Este documento descreve a hierarquia de modulos e o fluxo de dados do SoC-GR0040.

## Hierarquia de modulos

```
soc_top                      Wrapper de FPGA
  clk_wiz_0                  Gerador de clock (125 MHz -> 50 MHz)
  soc                        Integracao do SoC
    gr0041                   CPU com logica de interrupcoes
      int_controller         Arbitragem de prioridades (NVIC)
      gr0040                 Nucleo do processador
        control_unit         Descodificacao e sinais de controlo
        datapath             PC, SP, ALU, register file, imediatos
          registerfile       Banco de 16 registos de 16 bits
          addsub             Somador/subtrator
    ramh                     Byte alto da RAM
    raml                     Byte baixo da RAM
    ctrl_enc                 Codificador do barramento de controlo
    timer                    Periferico timer
    pario                    Periferico de I/O paralela
    pwm                      Periferico PWM
    uart                     Periferico UART
      baudrate_gen
      uart_tx
      uart_rx
```

## Topo de FPGA (soc_top)

O modulo `soc_top` adapta o SoC a board:

- Recebe `sysclk` a 125 MHz e gera `clk_50M` atraves do IP `clk_wiz_0`.
- Gera o reset do sistema: `rst = btn[0] | ~locked`, ativo enquanto o PLL nao
  estabilizar ou enquanto o botao 0 estiver premido.
- Mapeia os pinos fisicos: `par_i = {btn[3:0], sw[3:0]}` para a entrada paralela e
  os 4 bits baixos de `par_o` para os LEDs.
- Liga `pwm_o`, `uart_tx` e `uart_rx` aos pinos correspondentes.

## Integracao (soc)

O modulo `soc` liga o processador, a memoria e os perifericos:

- Instancia `gr0041` com o vetor de reset de codigo em `0x0020`.
- Memoria de dados e codigo em dois Block RAM (`ramh` e `raml`), um por byte, de
  forma a suportar acessos word e byte na mesma palavra.
- Gera os wait states atraves do sinal `rdy`, distinguindo acessos a RAM de acessos
  a I/O (selecionados por `d_ad[15]`).
- Codifica os sinais de controlo no barramento on-chip com `ctrl_enc`, que tambem
  produz o vetor de selecao `sel` a partir de `d_ad[11:8]`.
- Recolhe os sinais `rdy` dos perifericos e os pedidos de interrupcao no
  `int_req_vector`.

## Nucleo do processador (gr0040)

O nucleo segue uma organizacao classica control unit mais datapath:

- A `control_unit` descodifica a instrucao em `insn[15:12]` (opcode) e gera todos os
  sinais de controlo: escrita no register file, selecao de operandos da ALU, tipo de
  acesso a memoria, atualizacao de flags, controlo de PC e branches.
- O `datapath` contem o PC, o SP, a ALU (somador/subtrator mais logica e shift), o
  banco de registos e a expansao de imediatos. Produz os enderecos de instrucao
  (`i_ad`) e de dados (`d_ad`) e os dados a escrever (`do`).

### Flags de condicao

O datapath mantem quatro flags atualizadas pelas operacoes da ALU:

- `ccz`: resultado zero.
- `ccn`: bit de sinal do resultado.
- `ccc`: carry/borrow.
- `ccv`: overflow.

Estas flags alimentam a avaliacao das condicoes de branch na control unit.

### Imediatos

O datapath suporta dois modos de imediato:

- Formato normal: imediato de 4 bits em `insn[3:0]`, com extensao de sinal e
  ajustes de offset conforme a instrucao seja word ou byte.
- Prefixo IMM: a instrucao `IMM` (opcode 8) carrega um prefixo de 12 bits que se
  combina com o imediato de 4 bits da instrucao seguinte, formando um imediato de
  16 bits.

## Wrapper de interrupcoes (gr0041)

O `gr0041` envolve o nucleo e adiciona o suporte a interrupcoes, descrito em
detalhe em [interrupts.md](interrupts.md). Inclui o `int_controller` (arbitragem de
prioridades), a deteccao de flanco do pedido, a logica de preempcao e o priority
stack que permite o aninhamento de interrupcoes.

## Barramento on-chip

O barramento abstrai os sinais de controlo para os perifericos:

- `ctrl_enc` empacota os enables de leitura/escrita por byte (`oe`, `we`), o endereco
  do registo de controlo, o reset e o clock num unico barramento `ctrl` de 32 bits, e
  gera o vetor de selecao `sel` por periferico.
- `ctrl_dec`, instanciado dentro de cada periferico, desempacota `ctrl` e aplica a
  selecao local, expondo `clk`, `rst`, `oe`, `we` e o endereco de registo `ad`.

Os dados trocam-se no barramento bidirecional `data` de 16 bits, com os perifericos a
conduzir o barramento apenas quando selecionados.
