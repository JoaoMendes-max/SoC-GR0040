# SoC-GR0040

System-on-Chip de 16 bits descrito em Verilog, construido em torno do processador
GR0040. O projeto integra o nucleo do processador, memoria interna, um controlador
de interrupcoes com prioridades e um conjunto de perifericos (timer, I/O paralela,
PWM e UART), ligados por um barramento on-chip. O alvo de implementacao e uma FPGA
Xilinx, com sintese e implementacao em Vivado.

Projeto academico desenvolvido pelo Grupo 6 no ambito da unidade curricular de
Sistemas em Chip.

## Caracteristicas

- Processador GR0040 de 16 bits, arquitetura load/store, sem pipeline (multiciclo).
- 16 registos de 16 bits, com stack pointer dedicado e operacoes de stack (PUSH/POP).
- Conjunto de instrucoes proprio com ALU, acessos a memoria word e byte, saltos
  condicionais e prefixo de imediato de 12 bits.
- Controlador de interrupcoes (NVIC) com 8 fontes, 4 niveis de prioridade
  configuraveis e aninhamento preemptivo ate 4 niveis.
- Perifericos mapeados em memoria: timer, I/O paralela, PWM e UART.
- Barramento on-chip com codificacao/descodificacao de controlo e wait states.

## Estrutura do repositorio

```
rtl/
  top/            Topo do SoC e wrapper de FPGA
    soc_top.v       Wrapper de board: clock (clk_wiz), reset, pinos fisicos
    soc.v           Integracao do SoC: CPU + memoria + perifericos + barramento
  core/           Processador e interrupcoes
    gr0041.v        Wrapper do nucleo com logica de interrupcoes e priority stack
    gr0040.v        Nucleo do processador
    control_unit.v  Descodificacao de instrucoes e geracao de sinais de controlo
    datapath.v      Datapath: PC, SP, ALU, register file, imediatos
    registerfile.v  Banco de registos (dist_mem_gen_0)
    addsub.v        Somador/subtrator com carry
    int_controller.v Arbitragem de prioridades de interrupcao
  memory/         Memoria interna
    ramh.v          Byte alto da RAM (blk_mem_gen_0)
    raml.v          Byte baixo da RAM (blk_mem_gen_0)
  peripherals/    Perifericos e barramento
    bus/            Codificador e descodificador do barramento de controlo
    timer.v         Timer com prescaler e interrupcao
    pario.v         I/O paralela (switches, botoes, LEDs)
    pwm.v           Gerador PWM
    uart/           UART (TX, RX, gerador de baudrate)
docs/             Documentacao
```

## Documentacao

- [docs/architecture.md](docs/architecture.md): visao geral da arquitetura e hierarquia de modulos.
- [docs/isa.md](docs/isa.md): conjunto de instrucoes, formatos e codificacao.
- [docs/memory-map.md](docs/memory-map.md): mapa de memoria e espaco de I/O.
- [docs/peripherals.md](docs/peripherals.md): registos de cada periferico.
- [docs/interrupts.md](docs/interrupts.md): modelo de interrupcoes e NVIC.
- [docs/build.md](docs/build.md): dependencias de IP e fluxo de sintese em Vivado.

## Dependencias

O design instancia IP cores da Xilinx que nao estao versionados no repositorio e
devem ser regenerados no Vivado (ver [docs/build.md](docs/build.md)):

- `clk_wiz_0`: gerador de clock (125 MHz para 50 MHz).
- `blk_mem_gen_0`: Block RAM usado por `ramh` e `raml`.
- `dist_mem_gen_0`: memoria distribuida usada pelo banco de registos.

## Inicio rapido

1. Criar um projeto no Vivado e adicionar todos os ficheiros em `rtl/`.
2. Gerar os IP cores listados acima (ver [docs/build.md](docs/build.md)).
3. Definir `soc_top` como modulo de topo e associar os pinos a board alvo.
4. Sintetizar, implementar e gerar o bitstream.

## Notas de design

- O processador e multiciclo, sem pipeline. Os acessos a memoria que precisam de
  mais de um ciclo sao geridos pelo sinal de wait state `rdy`.
- A memoria de dados e codigo e partilhada (arquitetura de von Neumann), com a RAM
  dividida em dois bytes para suportar acessos word e byte.
- O espaco de I/O e distinguido pelo bit 15 do endereco, com cada periferico mapeado
  num bloco proprio. Detalhes em [docs/memory-map.md](docs/memory-map.md).
