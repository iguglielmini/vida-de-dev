# ADR 0019 — Área de estudos e XP fora do expediente

| Campo | Valor |
|---|---|
| Identificador | ADR-0019 |
| Versão de destino | V1 |
| Status da decisão | Área de estudos: CONFIRMADA. DevLab V1 (sete modos, direção visual, tabela de tempo/energia/XP, antirrepetição por melhor XP, política de relógio, schema 16, acesso fora do expediente): CONFIRMADO em 2026-12-24. Expansão de catálogo e evolução dos modos: PROPOSTAS. |
| Status de execução | IMPLEMENTADA como candidata (DevLab V1, 25 desafios piloto). |
| Aceite visual | PENDENTE |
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

## Revisão 2026-12-24 — DevLab V1

Origem: pacote `vida-de-dev-devlab-v1.zip` (direção visual em cinco pranchas aprovada, protótipo isolado). Integrado no jogo real; o protótipo continua em `_arquivo_local/pacotes/importados/devlab_v1/`.

### Confirmado pelo proprietário (2026-12-24)

- **Nome e acesso:** DevLab, pelo notebook da quitinete. Só fora do expediente: bloqueado em trânsito ou no escritório, com expediente aberto, com decisão de entrada ou daily pendente, com pausa manual, com distribuição inicial pendente e depois das 23:00.
- **Economia:** por faixa do atributo da área (1–20, 21–40, 41–60, 61–80, 81–100): 20/30/40/50/60 minutos, 5/7/9/11/13 de energia, 15/25/35/45/55 XP na correta, metade arredondada para baixo na parcial, 0 na errada. Repetir paga só a diferença para o melhor XP já ganho no id do desafio. Revisão e histórico não pagam.
- **Relógio:** parado com o DevLab aberto. Tempo e energia cobrados ao confirmar. Evento obrigatório no meio (aviso de entrada, chamada da daily, fim do dia) para o avanço e descarta o resto. Cancelar antes de confirmar não custa.
- **Save:** campo `GameState.estudos`, schema 16. Save 15 entra vazio, sem XP retroativo.

### Decisão técnica

- `DevLabRegras` (motor puro, avaliação dos sete modos e recompensa) e `DevLabSessao` (estado da tentativa na UI) vêm do pacote, adaptados aos ids do jogo (`back`).
- `Estudos` é o domínio: acesso, tentativa com id único persistido, reavaliação canônica da submission, energia, XP por `Progressao.conceder_xp` (evento `estudo:<tentativa>`) e histórico. Repetir o mesmo id de tentativa devolve o resultado já aplicado.
- `Game.estudo_confirmar` aplica, grava e desfaz em memória se a gravação falhar; só depois avança o relógio. O delta de XP calculado pela UI é ignorado.
- `JanelaDevLab` liga o componente `DevLab` ao Game e cobre o palco inteiro (sem HUD por trás).
- O banco de perguntas do teste técnico (`data/perguntas.json`) não foi reutilizado: o DevLab tem catálogo próprio com contexto, restrições e explicação por alternativa. Isso substitui a frase "Reusar o banco de perguntas existente" e a alternativa antes rejeitada de um segundo banco, de forma consciente: o teste técnico mede seleção com prazo; o estudo ensina com cenário.
- Estudo não gera bug do expediente, não muda confiança, não sobe stack e não atribui pontos.

### Proposta aguardando aprovação

- Expansão do catálogo e revisão técnica especializada das 25 questões piloto.
- Evolução dos modos (patches no Debugger, arrastar no Layout, inserir nós no System, sequência de ações no Incident, EXPLAIN comparável no Query, montar pipeline no AI Lab, oráculos e mutação no Test Lab), um modo por lote.
- Atalho pelo celular.

## Status

DevLab V1 CONFIRMADO com parâmetros aprovados em 2026-12-24. Execução CANDIDATA. Aceite visual e funcional PENDENTE.
