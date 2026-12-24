---
name: gameplay-design
description: Use quando uma tarefa do Vida de Dev propõe ou ajusta mecânica, balanceamento, números de regra (tempo do dia, salário, teste técnico, entrevista, daily, transporte, saúde, XP, atributos, pets) ou fim de jogo, ou quando alguém pede "deixa mais divertido/difícil".
---

# Design de gameplay do Vida de Dev

## Princípio

Número de regra é decisão do proprietário registrada em ADR. O agente mede, propõe e implementa o que está CONFIRMADO. Nunca ajusta balanceamento por gosto.

## Responsabilidades

- Traduzir pedido de mecânica em proposta verificável contra o escopo (ADR 0014).
- Separar o que está CONFIRMADO, PROPOSTO e PLANEJADO antes de tocar código.
- Medir o efeito de um ajuste (simulação em `core/simulation.gd`, testes) e registrar a medição como medição.
- Manter a sátira: o processo seletivo e o dia de trabalho são o humor; números absurdos precisam de justificativa no tom.

Não é desta skill: onde o código mora (`game-architecture`), textos e falas (`game-narrative`), tela (`game-ui-ux`). Para explorar ideias antes de propor, use `superpowers:brainstorming`.

## Quando acionar

- "Muda o tempo do teste", "entrevista está fácil", "pet deveria dar bônus", "adiciona freela".
- Qualquer número de `AGENTS.md` › "Regras que já estão no código".
- Nova fonte de XP, efeito de atributo, recurso de pet, fim de jogo.

## Estado atual que não pode ser presumido

- Progressão (ADR 0015) é candidata: nenhuma atividade concede XP, os oito atributos não têm efeito. Não ligue fonte nem efeito sem ADR aprovado.
- ADR 0011 (pets RPG) é PROPOSTO. Sem comida, água, estoque, bônus, balão ou comportamento novo de pet.
- Prioridade vigente é visual. Mecânica nova fora de ADR confirmado espera.
- Freela, startup, V2 (rede social) e V3 (networking) não começam.
- Café não é implementado.

## Fluxo

1. Leia `docs/decisions/README-RELEASES.md` e o ADR do domínio. Classifique o pedido: CONFIRMADO com parâmetros / CONFIRMADO sem parâmetros / PROPOSTO / fora de escopo.
2. Só o primeiro caso vira código. Nos outros, escreva a proposta (números, motivo, impacto, como medir) e pergunte ao proprietário. Não invente o parâmetro que falta.
3. Leia os números do código (`core/*.gd`), não da documentação. Se divergirem, o código vale e o doc é corrigido.
4. Antes de mudar, meça o estado atual (teste ou simulação). Depois, meça de novo. Ex.: a Entrevista V2 registrou taxa de aprovação por nível com escolha aleatória.
5. Mude o número e o teste juntos, em `core/` com `tests/test_*.gd` (`game-architecture`).
6. Atualize `docs/gameplay/<area>.md`, o ADR (execução/aceite separados) e `docs/roadmap/known-issues.md`.

## Validação

- Teste de regra cobre o limiar novo e os dois lados dele.
- Suíte com 0 falhas: `godot --headless -s tests/rodar_testes.gd`.
- Doc de gameplay lista o número que está no código.
- Aceite de gameplay continua PENDENTE até o proprietário registrar.

## Erros comuns

| Erro | Correção |
|---|---|
| "Parece razoável, vou usar 20%" | Parâmetro sem aprovação é proposta, não código |
| Copiar número do README | Ler `core/` |
| Mudar número sem mudar teste | Os dois na mesma tarefa |
| Declarar "balanceado" | Registrar medição; aceite é do proprietário |
| Criar recurso paralelo (ração, moeda, energia extra) | Usar o estado existente ou propor ADR |
