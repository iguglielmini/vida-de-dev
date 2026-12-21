# ADR 0019 — Área de estudos e XP fora do expediente

| Campo | Valor |
|---|---|
| Identificador | ADR-0019 |
| Versão de destino | V1 |
| Status da decisão | Área de estudos com XP por acerto: CONFIRMADA. Quantidade de perguntas, XP, duração, energia e repetição: PROPOSTOS. |
| Status de execução | PLANEJADA. Não há modo de estudo. O banco de perguntas existe. |
| Aceite visual | Não se aplica até haver tela |
| Data | 2026-12-21 |
| Origem | Pacote, onde era o ADR 0018 |
| Relacionados | [0015](0015-progressao-origens-e-atributos.md), [0017](0017-recrutamento-entrevista-e-estagio.md), [0018](0018-remoto-e-minigames.md) |

## Contexto

Conferido em 2026-12-21:

- `BancoPerguntas` carrega `data/perguntas.json` com níveis `junior`, `pleno`, `senior`.
- São 69 perguntas: `geral` 14, `front` 12, `back` 13, `mobile` 10, `devops` 10, `dados` 10. **Não há perguntas de IA nem de QA.**
- O teste técnico e a entrevista usam esse banco com prazos e candidatura.

## Problema

O jogador precisa evoluir desempregado ou ao mudar de área. Sem limite, repetir a mesma pergunta vira fonte infinita de XP.

## Decisão

### Confirmado pelo proprietário

Plataforma fictícia de estudos, fora do expediente ou desempregado. Fluxo:

1. Escolher a especialização.
2. Escolher a dificuldade.
3. Responder perguntas técnicas.
4. Ver feedback e explicação.
5. Ganhar XP pelo desempenho.
6. Subir de nível.
7. Distribuir pontos.

Reusar o banco de perguntas existente.

### Proposta aguardando aprovação

- Nome de trabalho: UdêMim. Não aprovado para publicação.
- Acesso pelo computador da moradia; atalho no celular a decidir.
- Trilhas: Frontend, Backend, DevOps, IA, QA. Carisma, Humor e Energia não viram perguntas técnicas obrigatórias.
- 5 perguntas por sessão, +10 XP por acerto no básico, até 50 por sessão. Faixas intermediária e avançada a definir. Sem XP por erro nem bônus de conclusão.
- Duração e custo de energia pelo relógio do jogo. Sem cronômetro real.
- Cada pergunta com id, área, dificuldade, alternativas, resposta, explicação e versão. Humor fica no feedback, nunca numa alternativa errada que pareça certa.
- Sessão separada da candidatura: nada de prazo, nota ou resultado do teste seletivo.

### Contra ganho ilimitado de XP

- Sem pergunta repetida dentro da sessão.
- Cada pergunta credita XP uma vez por janela de tempo de jogo registrada. Pergunta repetida dentro da janela pode ser respondida para aprender, com XP zero ou reduzido.
- Ids estáveis de sessão e de pergunta. Abrir, fechar, reiniciar ou carregar não credita de novo.
- Limite diário de sessões ou custo crescente de energia, a escolher.
- Estudo não concorre com o expediente sem regra explícita. A tela diz por que está indisponível.

## Alternativas consideradas

- **XP por tempo passivo.** Rejeitada: não exige aprender.
- **Segundo banco ou motor de perguntas.** Rejeitada: duplica conteúdo e validação.
- **Perguntas online.** Rejeitada para o MVP.

## Consequências

O banco precisa crescer: perguntas de IA e QA não existem e cada trilha precisa de mínimo por dificuldade. Curadoria técnica e testes de regressão do conteúdo passam a ser contínuos.

## Dependências

[0015](0015-progressao-origens-e-atributos.md) (XP e níveis), [0017](0017-recrutamento-entrevista-e-estagio.md) (banco compartilhado com o teste), [0018](0018-remoto-e-minigames.md) (concorrência com o expediente).

## Compatibilidade

O teste técnico atual não muda. Perguntas novas não alteram ids existentes. Estado de sessão persistido só se a retomada for aprovada, pelo ADR 0003.

## Critérios de aceite

- 0% e 100%, banco vazio, trilha sem conteúdo, abandono, retorno, save.
- Mesma pergunta não credita duas vezes na janela.
- Uma sessão jogável por trilha.

## Pendências

Quantidade de perguntas, XP por dificuldade, janela de repetição, energia e duração, retomada de sessão, nome da plataforma, banco mínimo de IA e QA.

## Status

Funcionalidade CONFIRMADA; parâmetros PROPOSTOS. Execução PLANEJADA.
