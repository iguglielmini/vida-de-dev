# ADR 0018 — Trabalho remoto, minigames profissionais e senioridade

| Campo | Valor |
|---|---|
| Identificador | ADR-0018 |
| Versão de destino | V1 |
| Status da decisão | Escopo, senioridades e tarefa acima do cargo: CONFIRMADOS. Modelo de tarefa, pesos e XP: PROPOSTOS. |
| Status de execução | PARCIAL. Remoto, expediente e desafios existem. Estagiário, IA, QA e XP não existem. |
| Aceite visual | PENDENTE para o posto remoto na moradia |
| Data | 2026-12-21 |
| Origem | Pacote, onde era o ADR 0017 |
| Relacionados | [0009](../0009-posto-tres-quartos.md), [0010](../0010-sala-e-desktop.md), [0015](0015-progressao-origens-e-atributos.md), [0017](0017-recrutamento-entrevista-e-estagio.md), [0020](0020-vida-domestica-e-qualidade-visual.md) |

## Contexto

Comportamento atual, conferido em 2026-12-21:

- `Trabalho.remoto(s)` existe. Jornada, confiança, onboarding, daily, sprint e justificativa estão em `Trabalho`, `AgendaTrabalho` e `DesafiosTrabalho`.
- `DesafiosTrabalho.CATALOGO` tem desafios de `front`, `mobile`, `back`, `devops` e `dados`. Não há área IA nem QA; há desafio de agente de IA dentro de outra área.
- A cada 3 entregas revisadas a stack sobe 1, até 5.
- O posto de costas (ADR 0009) e a sala com desktop (ADR 0010) estão em uso.

## Problema

O MVP precisa de remoto como experiência central, minigames das cinco hard skills novas e senioridade separada do nível, sem reescrever o motor de expediente nem criar um segundo relógio.

## Decisão

### Confirmado pelo proprietário

- Trabalho remoto no computador da moradia, com minigames da especialidade.
- Presencial e híbrido continuam.
- Senioridades: estagiário, júnior, pleno, sênior. Nível do personagem não é senioridade.
- A dificuldade da tarefa pode ser maior que o cargo. Exemplo de sátira: o estagiário recebe "Migrar o monólito para microsserviços", dificuldade sênior, e o chefe diz "É só dividir o sistema em partes. Coisa rápida."
- Reusar expediente, daily, sprint, jornada e desafios.

### Proposta aguardando aprovação

Evolução dos minigames:

| Área | Primeiro protótipo | Dificuldade maior | Aprendizado | Consequência de erro |
|---|---|---|---|---|
| Frontend | Montar layout ou componente | Estado, responsividade, acessibilidade | Explicação da solução | Retrabalho na sprint |
| Backend | Achar bug, ordenar chamada de API ou SQL | Transação, concorrência, arquitetura | Explicação | Incidente ou retrabalho |
| DevOps | Ordenar pipeline, diagnosticar deploy | Rollback, observabilidade, incidente | Explicação | Deploy falho, estresse |
| IA | Escolher prompt, classificar resposta | Avaliação, contexto, ferramentas | Explicação | Retrabalho |
| QA | Achar bug, escolher testes | Cobertura, regressão, borda | Explicação | Bug em produção |

- A primeira entrega pode reaproveitar o formato de escolha atual antes de criar quebra-cabeças novos.
- Tarefa com id estável, área, cargo (leitura), dificuldade, prazo, pontuação e XP. O resultado e a recompensa usam a jornada persistida. Id de conclusão impede recompensa repetida.
- Recompensa: XP pelo motor único do [0015](0015-progressao-origens-e-atributos.md); efeitos em energia, humor e estresse pelo core atual. Sem pagar por clique, frame ou reabertura.
- Frequência de tarefa acima do cargo, recompensa e consequência a balancear. Não pode ser constante.
- Pedir ajuda, adiar e resultado parcial só se testados. Hora extra e perda de salário não entram sem decisão.
- Sem API de IA online para jogar. Conteúdo local e validado.

## Alternativas consideradas

- **Novo motor de jornada.** Rejeitada: o atual cobre relógio, presença e demissão.
- **Dificuldade sobe só com o nível.** Rejeitada: tira a sátira e o contexto da empresa.
- **Minigame só visual.** Rejeitada: sem recompensa não fecha o ciclo do MVP.

## Consequências

Mais conteúdo por área e por dificuldade, e balanceamento junto com recrutamento e estudo. Desafios de Mobile e Dados continuam até a decisão do [0015](0015-progressao-origens-e-atributos.md).

## Dependências

[0015](0015-progressao-origens-e-atributos.md) (XP e atributos), [0017](0017-recrutamento-entrevista-e-estagio.md) (estagiário), [0020](0020-vida-domestica-e-qualidade-visual.md) (posto na moradia), ADRs 0009 e 0010.

## Compatibilidade

Jornada em andamento continua ao carregar. A contagem a cada 3 entregas só muda depois da aprovação da transição para XP. Nenhum desafio atual é removido.

## Critérios de aceite

- Remoto sem transporte, início e fim de jornada, daily, sprint, pausa, save.
- Acerto, erro e parcial; XP único por tarefa; cargo e dificuldade exibidos separados.
- Ao menos um desafio jogável por área nova.
- GIF real do posto, do minigame e da conclusão, inclusive com reduzir movimento.

## Pendências

Pesos de tarefa acima do cargo, valores de XP, impacto dos atributos no resultado, rotina e salário do estagiário, destino dos desafios de Mobile e Dados.

## Status

Escopo CONFIRMADO; modelo PROPOSTO. Execução PARCIAL.
