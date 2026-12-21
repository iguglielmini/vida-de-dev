# ADR 0016 — Financiamento estudantil e economia da formação

| Campo | Valor |
|---|---|
| Identificador | ADR-0016 |
| Versão de destino | V1 |
| Status da decisão | Faculdade R$ 1.000 × 60: CONFIRMADA. Calendário, regiões, atraso e Bootcamp: PROPOSTOS. |
| Status de execução | PLANEJADA. O código ainda usa a regra antiga. |
| Aceite visual | Não se aplica até haver tela |
| Data | 2026-12-21 |
| Origem | Pacote, onde era o ADR 0015 |
| Relacionados | [0003](../0003-persistencia-versionada.md), [0015](0015-progressao-origens-e-atributos.md) |

## Contexto

Comportamento atual, conferido no código em 2026-12-21:

- `Catalogo.ORIGENS["faculdade"].divida`: parcela base de 30.000 centavos × 24.
- `Catalogo.ORIGENS["bootcamp"].divida`: 25.000 centavos × 12.
- Autodidata sem dívida.
- `Simulation.nova_partida` cria a dívida em `s.dividas`. O valor passa por `Catalogo.parcela_na_regiao`, que escala a parcela pelo aluguel da cidade em relação a R$ 650 e arredonda para R$ 10.
- O Banco emite contas e o jogador paga manualmente. Rendimento e calendário seguem o motor atual.

## Problema

A Faculdade agora começa no nível 5 com 10 pontos ([0015](0015-progressao-origens-e-atributos.md)). O proprietário quer compensar essa vantagem com um financiamento maior. A regra nova não pode duplicar cobrança nem mudar dívidas de saves antigos.

## Decisão

### Confirmado pelo proprietário

- Faculdade: R$ 1.000 por mês durante 60 meses, total de R$ 60.000. Em centavos: 100.000 × 60 = 6.000.000.
- Saves antigos mantêm a dívida contratada. Nada é reprecificado.
- Autodidata continua sem dívida.

### Proposta aguardando aprovação

- **Regiões.** O valor confirmado é em reais. Hoje `parcela_na_regiao` mudaria o total fora de João Pessoa. Decidir se a Faculdade fica fixa em R$ 1.000 no Brasil, se escala por cidade e como fica nas regiões em outra moeda.
- **Bootcamp.** O pedido não alterou a dívida dele. A regra atual (25.000 × 12, escalada por região) segue até o proprietário decidir manter, mudar ou remover.
- **Calendário.** Primeira parcela 30 dias de jogo após o início, depois mensal pelo Banco. Confirmar com o calendário civil atual.
- **Política.** Sem juros e sem multa no início. Pagamento continua manual. Antecipação opcional, com UX a decidir. Quitação fecha em exatamente 60 parcelas, sem 61ª.
- **Banco.** Mostrar saldo devedor, parcelas pagas, próximo vencimento e estado.
- Frase candidata: "O diploma chegou. O boleto também."

## Alternativas consideradas

- **Elevar a dívida em saves antigos.** Rejeitada: punição retroativa, contra o ADR 0003.
- **Débito automático.** Rejeitada: o Banco atual é manual por decisão anterior.
- **Juros desde o início.** Adiada: aumenta o balanceamento antes de saber se a origem é viável.
- **Carteira ou financiamento paralelo ao `s.dividas`.** Rejeitada: duas fontes de dívida.

## Consequências

A Faculdade vira uma escolha com risco real. É preciso simular 60 ciclos, desemprego no começo e a soma com o aluguel (exemplo da conversa: R$ 650 + R$ 1.000 = R$ 1.650 fixos no Brasil) para verificar se a origem continua jogável. Salário e aluguel não mudam para disfarçar o balanceamento sem aprovação.

## Dependências

[0015](0015-progressao-origens-e-atributos.md) (vantagem da Faculdade), Banco e calendário atuais.

## Compatibilidade

Só novas partidas recebem a dívida nova. Se for preciso campo novo, segue o ADR 0003 no próximo schema livre. Migração voluntária de saves antigos para a regra nova, se houver, é decisão separada.

## Critérios de aceite

- 60 vencimentos, total exato, sem duplicação ao carregar, trocar de cena ou avançar vários dias.
- Quitação parcial, saldo insuficiente, ano bissexto e mudança de região testados.
- Save antigo mantém parcelas, valores e pagamentos.

## Pendências

Regra regional e de moeda, dívida do Bootcamp, data da primeira parcela, atraso, antecipação e conquista de quitação.

## Status

Valor e prazo CONFIRMADOS; operação PROPOSTA. Execução PLANEJADA.
