# ADR 0025 — Expediente V2: pontualidade, quadro de sprint, daily, reuniões, XP e Agenda

| Campo | Valor |
|---|---|
| Identificador | ADR-0025 |
| Versão de destino | V1 |
| Status da decisão | Parâmetros CONFIRMADOS pelo proprietário em 2026-12-24 (ver Decisões). |
| Status de execução | Lotes 1, 2 e 3 CANDIDATOS; Videochamada V3 e Kanban do quadro CANDIDATOS; lote 4 PLANEJADO. |
| Aceite visual | Pendente |
| Relacionados | [0015](0015-progressao-origens-e-atributos.md), [0018](0018-remoto-e-minigames.md), [0023](0023-entrevista-v2-dialogos.md), [0024](0024-hud-e-controle-temporal.md) |

## Contexto

O expediente está em `Trabalho` (jornada, sprint, entrada, justificativa), `AgendaTrabalho` (daily), `DesafiosTrabalho` (desafios por stack) e na cena `scenes/trabalho/`. O relógio é central em `Game` + `GameClock`, com motivos de pausa ([0024](0024-hud-e-controle-temporal.md)). O pedido "Expediente V2" foi dividido em quatro lotes.

## Lote 1 — Pontualidade (P0)

### Causa raiz

No remoto, `Trabalho.agir("iniciar")` só aceitava a partir do minuto exato do início, e o atraso era `minuto da ação − início`. O aviso `hora_trabalho` chegava às 09:00 e pausava o relógio, mas abrir o celular e entrar na cena do expediente **retomavam** a pausa. A navegação até o botão (celular → Expediente → transição de cena → Iniciar) acontecia com o relógio andando: a 20 s por hora, 5 s reais viram 15 minutos de jogo. Resultado: quem iniciava "às 09:00" registrava atraso, perdia confiança e caía na conversa de justificativa.

O pedido citava uma "janela de liberação de 30 segundos". Ela não existia no código; a única janela de 30 era a da daily, em minutos de jogo.

### Decisão (confirmada pelo proprietário)

- `Trabalho.JANELA_ENTRADA = 30` **minutos de jogo**: a partir de 30 minutos antes do início a entrada é pontual. Em tempo real: 30 s no ritmo normal, 20 s no rápido, 10 s no máximo.
- Remoto recebe o aviso na abertura da janela (`Trabalho.aviso_entrada`); presencial continua com 120 minutos de antecedência para o trajeto. Remoto não tem deslocamento.
- `Trabalho.decisao_entrada_pendente(s)`: enquanto a entrada não for decidida, `Game` mantém a pausa automática `expediente` em qualquer cena. Abrir o celular e trocar de cena não retomam mais o relógio. Saem da decisão: iniciar (remoto), sair para o trabalho (presencial) ou "Agora não".
- `_entrar` registra `jornada.entrada_minuto` uma vez só. Atraso = max(0, minuto efetivo − início): na janela ou exatamente no horário não há atraso, penalidade nem conversa. No presencial o minuto efetivo é a chegada; atraso de trajeto continua real.
- Modal global de entrada (no mesmo `ConviteDaily` da daily): "Iniciar expediente" (remoto, registra a entrada com o relógio parado e só depois troca de cena), "Ir para o trabalho" (presencial) e "Agora não".
- Sem campo novo no save: os dados ficam em `trabalho.jornada` (schema 15).

## Decisões dos lotes seguintes (confirmadas em 2026-12-24)

- **Sprint:** 10 dias úteis. Sprint em andamento num save antigo termina como está; as novas nascem com 10 dias.
- **Fibonacci:** 1 = 4 h, 2 = 1 dia, 3 = 2 dias, 5 = 3 dias, 8 = 4 dias, 13 = 5 dias, 21 = 1 sprint.
- **Retrabalho:** 1 ponto por bug (parcial gera 2 bugs, errada gera 10). A estimativa original não muda; o retrabalho é somado à parte.
- **XP:** 50 XP por ponto Fibonacci concluído, uma vez por atividade, pelo motor da [0015](0015-progressao-origens-e-atributos.md). Retrabalho de bug não dá XP.

## Lote 2 — Quadro de sprint, Fibonacci e bugs

Regras confirmadas pelo proprietário em 2026-12-24: a estimativa é só planejamento; um desafio decide o card; card de bug segue a mesma regra; desafios novos por stack e senioridade.

### Modelo (`core/quadro_sprint.gd`, sem campo novo no save)

- `trabalho.sprint` ganha `versao: 2`, `numero`, `inicio_dia` e `features` (`id`, `nome`, `pontos`, `inicio_dia`, `prazo_dia`). Os cards continuam em `sprint.tarefas` para não quebrar quem lê o quadro.
- Cada sprint nova planeja 21 pontos (`CAPACIDADE`) em features Fibonacci (`PLANOS`: 13+8, 8+8+5, 13+5+3 ou 21, por semente). Cada feature se divide em atividades (`DIVISOES`) cuja soma é exatamente a pontuação da feature. O prazo da feature vem da tabela Fibonacci contada em dias úteis e não é recalculado pelas atividades.
- Card: `codigo` (T-sprint.nn, B-sprint.nn para bug, L-nn para legado), `feature`, `tipo` (atividade ou bug), `titulo`, `pontos`, `etapa` (a_fazer, andamento, concluida), `bugs`, `tentativas`, `variante`; bug tem `origem` e `origem_codigo`.
- Cada atividade é um bloco de 90 min com um desafio, como antes. A estimativa aparece no quadro, nas colunas e nos indicadores, mas não muda o tempo do bloco.

### Resultado do desafio (`QuadroSprint.aplicar_resultado`)

| Resposta | Card | Bugs | Card novo |
|---|---|---|---|
| Correta | concluída | 0 | nenhum |
| Parcial | concluída | +2 | bug de 2 pontos |
| Errada ou tempo esgotado | volta para andamento | +10 | bug de 10 pontos |

A mesma tabela vale para o card de bug. A estimativa original nunca muda. Indicadores calculados dos cards (`QuadroSprint.indicadores`): planejados, retrabalho, esforço total, concluídos e restantes, por sprint ou por feature.

`aprender` (+1 stack a cada 3 entregas) e `Consequencias.registrar_entrega` continuam valendo só para atividades concluídas; card de bug não conta como entrega. A troca dessa recompensa pelo XP fica para o lote 3.

### Desafios

- Novo catálogo `data/expediente_v2/desafios.json`: front, back, mobile, devops e dados × júnior, pleno e sênior, 3 por combinação (45), cada um com 1 correta, 1 parcial e 2 erradas, embaralhadas de forma estável por partida, card e tentativa. Também traz nomes de features e atividades por stack.
- Senioridade vem do emprego (`nivel` da candidatura, com o cargo como reserva).
- Para preservar os minigames visuais que já funcionavam (prévia de cor, login, dashboard e a pipeline de três etapas), cards de índice par usam o catálogo antigo `DesafiosTrabalho.CATALOGO`; no card de bug par, o desafio de revisão. Cards ímpares usam o catálogo novo.

### Fim da sprint e save antigo

- Review por pontos: meta cumprida quando todas as atividades planejadas foram concluídas. Cards pendentes (bugs incluídos) e suas features passam para a próxima sprint; a sprint nova completa a capacidade só com o que sobrar de 21 pontos.
- Sprint de save antigo é convertida na primeira atualização (`QuadroSprint.migrar_legado`): mantém dias e dias decorridos, cada tarefa vira card de 1 ponto na feature "Backlog da sprint anterior", revisão volta para andamento e nenhum bug é criado retroativamente.

### Interface (`ui/computador_trabalho.gd`)

Cabeçalho com data e hora (o nome da empresa já está no título da cena, logo acima), sprint e dia, nível e XP, feature atual com pontos e prazo, próxima daily. Três colunas com soma de pontos, borda lilás discreta e rolagem própria; card escuro com código, pontos, estado (Iniciar, Continuar, Concluído), título e bugs; faixa à esquerda vermelha para bug, dourada para a feature atual e lilás para as demais; concluído em verde; foco de teclado com borda azul. A primeira versão usava texto dourado sobre card claro e ficou ilegível na captura; foi trocada. Rodapé com pausa, almoço, cumprir restante e indicadores. Não recebemos a referência visual aprovada do quadro; a composição segue a identidade do jogo (azul-noite, lilás, dourado) e fica candidata a aceite visual.

### Compromissos

- Errar repetidamente acumula bugs sem teto. É intencional (retrabalho é custo), mas pode precisar de limite se o playtest mostrar backlog impossível.
- O texto dos 45 desafios novos é conteúdo candidato e deve ser revisado.

## Lote 3 — Daily, reuniões, XP e toast de nível

Decisões do proprietário em 2026-12-24: a regra antiga de +1 stack a cada 3 entregas foi descontinuada e o XP passa a ser a única fonte nova de recompensa de progressão; só o minigame lê também a Evolução.

### Fim do +1 stack e consumidores de `s.stacks`

`DesafiosTrabalho.aprender` foi removida. `s.stacks` não cresce mais pelo trabalho; valores já conquistados ficam no save como estão. `s.trabalho.experiencia` continua salvo, sem uso. Consumidores mapeados:

| Consumidor | Lê | Depois do lote 3 |
|---|---|---|
| Poderes N1–N5 do minigame (`DesafiosTrabalho.nivel`) | stack da área | maior entre a stack congelada e o atributo da Evolução ÷ 20 (front→Front-end, back→Back-end, devops→DevOps, dados→IA, mobile→Front-end) |
| Teste técnico (ajudas e tempo extra, `ProcessoSeletivo`) | stack da vaga | sem mudança neste lote; stack congelada. Integração com a Evolução é pendência arquitetural |
| Linkadão (`stack_jogador`) | stack da vaga | sem mudança neste lote; stack congelada. Integração com a Evolução é pendência arquitetural |
| Entrevistas | stack / impressão | sem mudança neste lote. Integração com a Evolução é pendência arquitetural |
| Fim de jogo (soma de skills, `Consequencias`) | todas as stacks | sem mudança |

Nenhum atributo é convertido em stack, e nenhuma stack em atributo ([0015](0015-progressao-origens-e-atributos.md)). Mobile não equivale a Front-end, e Dados não equivale a IA: o minigame só usa esses pares como adaptador temporário de leitura.

### Adaptadores Mobile/Front-end e Dados/IA

- `DesafiosTrabalho.ATRIBUTO_DA_STACK`: `mobile` → `front`, `dados` → `ia`. Só o poder do minigame lê isso.
- Não há conversão definitiva dos valores legados. `s.stacks.mobile` e `s.stacks.dados` permanecem no save.
- A especialização Mobile continua com desafios e vagas próprias; ler Front-end no poder não torna as duas stacks a mesma habilidade.

### XP

- 50 XP por ponto Fibonacci, quando uma atividade é concluída (correta ou parcial), uma vez por card (`card.xp_pago`, evento `trabalho:<candidatura>:<código>` no motor de progressão).
- Card de bug, errada, tempo esgotado e trabalho anterior a este lote não pagam. Sem schema novo.
- A distribuição inicial pendente bloqueia o expediente inteiro. Não há caminho jogável para concluir atividade sem receber XP.
- `trabalho.ultimo_xp` guarda o último crédito para o aviso.
- Resultado do desafio, geração de bug e crédito de XP acontecem uma vez: `desafio.aplicado`, `card.resultado_aplicado` e o ID do evento no motor. Save e load não repetem.

### Toast

`ui/toast_progresso.gd` (instalado pelo `Game`, ao lado do convite): área segura (222, 46, 400×28) no centro, abaixo da HUD da casa e do título do expediente, acima do desktop e do rodapé. Não cobre textos, indicadores nem botões. `mouse_filter` ignorado, fila sem duplicar, some em 3,2 s, sem deslizar com "Reduzir movimento". Mostra "+N XP" e "Nível N!". O aviso de nível que a casa exibia saiu para não duplicar. O desktop do expediente começa em y=76 para deixar essa faixa livre.

### Daily

- Ação que avança o relógio (pausa, almoço, call, cumprir restante) para no minuto da chamada da daily (`Trabalho.minuto_da_chamada`); antes ela atravessava a janela e virava falta sem o jogador ver o convite. O saldo de minutos fica em `jornada.saldo_acao` e retoma quando a daily termina, é recusada ou vira falta.
- O relógio fica parado também durante a reunião; só a resposta consome os 15 minutos.
- Convite com empresa, horário, participantes (gestor, colega e você) e três ações: Entrar, Adiar 5 min (uma vez por daily) e Não participar (status `recusada`, −3 de confiança, sem justificativa depois, uma vez por dia). Na segunda chamada, Adiar some.
- Minigame aberto quando a daily chama: volta ao mesmo desafio, com prazo e início do bloco deslocados pelos 15 minutos da reunião.

### Videochamadas

`ui/videochamada_trabalho.gd` mostra onboarding, daily, conversa sobre ausência e a call do colega no visual da Entrevista V2 (tema, cenários, moldura, paper doll, legenda e respostas com 42 px de altura mínima). As respostas e consequências continuam nas mesmas ações de `Trabalho`; só a apresentação mudou. A sala do dev deixa de aparecer durante essas conversas.

### Videochamada V3 (2026-12-24, candidata a aceite visual e funcional)

Correção de apresentação a partir do mockup aprovado e do `layout.json` do pacote Videochamada V3 (referência em `referencia/videochamada_v3/`). Detalhe em [videochamada-v3-integracao.md](../../art/production/videochamada-v3-integracao.md).

- Componente de apresentação `ui/videochamada_v3/videochamada_v3.tscn` (`VideochamadaV3`): cabeçalho único, corpo 40/60 (câmeras à esquerda, fala e alternativas à direita), rodapé exclusivo com microfone, câmera e encerrar. Tema e 9-slices da Entrevista V2, cores da `Paleta`, VT323. `ui/videochamada_trabalho.gd` virou o adaptador: monta participantes e Paper Doll com o enquadramento da Entrevista V2 e emite as mesmas ações.
- A reunião ocupa o palco 844×390 e esconde título, HUD textual, rodapé global e celular aberto; nada fica clicável ou focável por trás.
- Relógio: além da daily (motivo `daily`), onboarding, conversa e call do colega congelam pelo motivo automático `reuniao` (`Game.MOTIVO_REUNIAO`) enquanto a reunião está na tela. O custo em minutos de cada resposta não mudou.
- Encerrar pede confirmação e só usa regra existente: no onboarding equivale a "pular em 5 min" e na call do colega a "Fingir que caiu a conexão"; daily e conversa só terminam com resposta.
- Cadastro: `Trabalho.COLEGAS` declarava aparência sem `cabelo` para Beto e Caio, e o padrão `baguncado` (sem arte) os mandava ao `BonecoDev`. Ambos receberam `cabelo: curto`, do catálogo existente; as outras chaves não mudaram. Sem migração de save.
- Sem campo novo no save, sem mudança em XP, sprint, agenda, progressão ou na Entrevista V2.

### Refinamento visual e funcional (2026-12-24, candidato)

Apresentação. Regras de XP, Fibonacci, bugs, confiança, pontualidade e expediente não mudaram. Schema do save inalterado. Lote 4 não começou.

- Videochamada V3: estrutura aprovada (câmeras à esquerda, diálogo à direita, controles no rodapé). Principal em 2×, recorte de rosto, ombros e busto; secundárias na escala anterior. Paper Doll, proporção e pele preservados. Cenário com `modulate` leve, figura sem tintura. Daily e conversa: Encerrar desligado e motivo no rodapé. Onboarding e call: confirmação e consequências existentes.
- Tito: `cabelo` de `baguncado` para `curto`. Demais chefes, colegas e recrutadores já tinham combinação no catálogo. `Aparencia.gerar_npc` ainda pode sortear `cavanhaque`, sem arte; isso não entra no elenco fixo das reuniões.
- Quadro: Kanban com cabeçalho único (empresa, data, relógio oficial, energia, estresse, nível e XP), indicadores da sprint, daily em área própria, três colunas e rodapé escuro com as mesmas ações.
- Pontos: sprint nova continua 21. Backlog legado de 30 tarefas de 1 ponto soma 30; um parcial abre bug de 2 e as colunas passam a 32. Valores intactos.

## Pendências

Agenda mensal (lote 4; não iniciado). Revisar o texto dos 45 desafios e o custo de "Não participar". Integrar atributos de Evolução ao Linkadão, ao teste técnico e às entrevistas, no lugar da dependência permanente das stacks congeladas. Aceite visual do lote 3, da Videochamada V3 e do Kanban. Reunião com PO não existe no jogo.
