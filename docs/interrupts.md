# Interrupcoes

O suporte a interrupcoes esta dividido entre o controlador de prioridades
(`rtl/core/int_controller.v`) e a logica de aceitacao, preempcao e aninhamento no
wrapper do processador (`rtl/core/gr0041.v`).

## Visao geral

- 8 fontes de interrupcao, indexadas de 0 a 7 no `int_req_vector`.
- 4 niveis de prioridade, codificados em 2 bits. O valor 0 e a prioridade mais alta
  e o valor 3 a mais baixa.
- Arbitragem combinacional: entre os pedidos ativos, vence o de prioridade mais alta.
- Aninhamento preemptivo: uma interrupcao de prioridade superior pode interromper o
  handler em curso, ate uma profundidade de 4 niveis, gerida por um priority stack.

## Controlador de prioridades (NVIC)

O `int_controller` mantem um registo de prioridade por fonte (8 entradas de 2 bits).
A arbitragem percorre as fontes ativas e seleciona a de menor valor de prioridade,
produzindo:

- `int_req`: existe pelo menos um pedido ativo.
- `int_req_id`: indice da fonte vencedora.
- `winning_prio`: prioridade da fonte vencedora.

Prioridades por defeito no reset:

| Fonte | Prioridade |
|-------|------------|
| 0     | 0 (mais alta) |
| 1     | 1          |
| 2     | 2          |
| 3 a 7 | 3 (mais baixa) |

As prioridades sao reconfiguraveis por software escrevendo na regiao do NVIC em
`0x8300`: o indice da fonte vem de `d_ad[3:1]` e o novo valor de prioridade dos 2
bits baixos do dado escrito.

## Aceitacao, preempcao e aninhamento

A logica em `gr0041` controla quando uma interrupcao e aceite:

- Deteta o flanco do pedido e mantem um bit de pendente.
- Uma interrupcao so e aceite quando as interrupcoes estao habilitadas, nao ha outra
  interrupcao a ser servida no mesmo instante, e ou nao ha handler ativo ou o novo
  pedido tem prioridade superior ao handler em curso (preempcao).
- Na entrada, a prioridade atual e empurrada para o priority stack e a prioridade do
  novo handler passa a corrente.
- No retorno (`RETI`, que leva o endereco de instrucao a `0x0000`), a prioridade
  anterior e restaurada do stack. Quando o stack esvazia, o estado volta a sem
  interrupcao ativa.

O identificador da fonte vencedora e propagado ao datapath como vetor de entrada do
handler, dirigindo o fluxo de execucao para a rotina de servico correspondente.

## Ligacoes no SoC

No `rtl/top/soc.v`, as fontes do `int_req_vector` sao ligadas da seguinte forma:

- Bit 0: UART.
- Bit 2: Timer.
- Restantes bits: nao usados nesta configuracao.

## Limitacao conhecida

No `rtl/top/soc.v`, o vetor de interrupcoes e parcialmente fixado a 0:

```
assign int_req_vector[7:5] = 3'b000;
assign int_req_vector[3:1] = 3'b000;
```

A segunda atribuicao fixa os bits 1, 2 e 3 a 0. No entanto, o bit 2 e tambem ligado a
saida de interrupcao do timer:

```
.int_req(int_req_vector[2])
```

Isto cria um conflito de driver sobre o bit 2, pelo que a interrupcao do timer nao
chega ao controlador nesta configuracao. Para a usar, o bit 2 deve ser removido da
atribuicao fixa a 0 e conduzido apenas pela saida do timer. A interrupcao da UART
(bit 0) nao e afetada, por estar fora das gamas fixadas a 0.
