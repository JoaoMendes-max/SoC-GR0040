# Conjunto de instrucoes (ISA)

O GR0040 e um processador de 16 bits, load/store, com instrucoes de 16 bits. Esta
descricao deriva diretamente da descodificacao em `rtl/core/control_unit.v` e
`rtl/core/datapath.v`.

## Formato geral

Cada instrucao tem 16 bits. O opcode ocupa os bits mais significativos:

| Bits   | Campo | Descricao                                  |
|--------|-------|--------------------------------------------|
| 15:12  | op    | Opcode                                     |
| 11:8   | rd    | Registo destino (ou condicao em branches)  |
| 7:4    | rs    | Registo fonte                              |
| 3:0    | imm   | Imediato de 4 bits ou campo de funcao      |

O campo de funcao da ALU e selecionado conforme o formato: nas instrucoes
registo-registo usa-se `insn[3:0]`; nas registo-imediato usa-se `insn[7:4]`.

## Opcodes

| op (hex) | Mnemonica | Descricao                                              |
|----------|-----------|--------------------------------------------------------|
| 0        | JAL       | Jump and link (guarda o PC de retorno)                 |
| 1        | ADDI      | Soma com imediato                                      |
| 2        | RR        | Operacao ALU registo-registo                           |
| 3        | RI        | Operacao ALU registo-imediato                          |
| 4        | LW        | Load word                                              |
| 5        | LB        | Load byte                                              |
| 6        | SW        | Store word                                             |
| 7        | SB        | Store byte                                             |
| 8        | IMM       | Prefixo de imediato de 12 bits                         |
| 9        | Bx        | Branch condicional                                     |
| 15       | RETI      | Retorno de interrupcao                                 |

## Funcoes da ALU

Aplicaveis aos formatos RR e RI. O codigo de funcao tem 4 bits.

| fn | Mnemonica | Operacao                                       |
|----|-----------|------------------------------------------------|
| 0  | ADD       | Soma                                           |
| 1  | SUB       | Subtracao                                      |
| 2  | AND       | E logico                                       |
| 3  | XOR       | Ou exclusivo                                   |
| 4  | ADC       | Soma com carry                                 |
| 5  | SBC       | Subtracao com borrow                           |
| 6  | CMP       | Comparacao (atualiza flags, nao escreve)       |
| 7  | SRL       | Shift right logico                             |
| 8  | SRA       | Shift right aritmetico                         |
| 9  | PUSH      | Empilha registo na stack                       |
| 10 | POP       | Desempilha da stack para registo               |

Notas:

- `CMP`, `PUSH` e `POP` nao escrevem o resultado no register file da forma habitual:
  `CMP` apenas atualiza flags, `PUSH` escreve na stack e `POP` le da stack.
- `ADC` e `SBC` propagam o carry entre operacoes, permitindo aritmetica de precisao
  superior a 16 bits.

## Branches condicionais

A instrucao `Bx` (opcode 9) usa o campo de condicao em `insn[11:8]`. O bit menos
significativo da condicao inverte o teste, permitindo as variantes negadas (por
exemplo, igual contra diferente). A base de cada condicao e:

| Condicao | Valor | Teste                |
|----------|-------|----------------------|
| BR       | 0     | Sempre               |
| BEQ      | 2     | Z                    |
| BC       | 4     | C                    |
| BV       | 6     | V                    |
| BLT      | 8     | N xor V              |
| BLE      | A     | (N xor V) ou Z       |
| BLTU     | C     | nao Z e nao C        |
| BLEU     | E     | Z ou nao C           |

O destino do branch e relativo ao PC, calculado a partir de um deslocamento com
extensao de sinal derivado de `insn[7:0]`.

## Stack

O datapath mantem um stack pointer (SP) dedicado, inicializado em `0x03FE` no reset.
`PUSH` decrementa o SP em 2 e escreve a palavra; `POP` le a palavra e incrementa o SP
em 2. A stack cresce em direcao a enderecos mais baixos.

## Registo de programa e reset

- O PC e inicializado no reset com o valor `i_ad_rst`, fixado em `0x0020` no
  `rtl/top/soc.v`.
- `JAL` calcula o endereco de destino na ALU e guarda o endereco de retorno.
- `RETI` forca o endereco de instrucao para `0x0000`, usado pela logica de retorno de
  interrupcao (ver [interrupts.md](interrupts.md)).
