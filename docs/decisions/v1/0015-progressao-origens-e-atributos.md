# ADR 0015 — Progressão RPG: origens, atributos, XP e níveis

| Campo | Valor |
|---|---|
| Identificador | ADR-0015 |
| Versão de destino | V1 |
| Status da decisão | Oito atributos, origens, curva de XP, pontos por nível, limites 1–100, permanência e migração do save: CONFIRMADOS no lote Evolução V1 (2026-12-22). Efeitos dos atributos em entrevista, trabalho e medidores, fontes e valores de XP, destino de Mobile e Dados: PENDENTES. |
| Status de execução | CANDIDATA A ACEITE VISUAL/FUNCIONAL. Domínio, save schema 15, distribuição inicial e app Evolução implementados; nenhuma atividade concede XP ainda. |
| Aceite visual | Não se aplica até haver tela |
| Data | 2026-12-21 (revisão 2026-12-22, lote Evolução V1) |
| Origem | Pacote, onde era o ADR 0014 |
| Relacionados | [0003](../0003-persistencia-versionada.md), [0014](../0014-escopo-e-evolucao-do-jogo.md), [0016](0016-financiamento-e-economia.md), [0017](0017-recrutamento-entrevista-e-estagio.md), [0018](0018-remoto-e-minigames.md), [0019](0019-estudo-e-banco-de-questoes.md) |

## Revisão 2026-12-22 — lote Evolução V1

Merge intencional do adendo do pacote `vida-de-dev-evolucao-v1-assets.zip`, que o chama de "ADR 0014" (numeração anterior à reconciliação; aqui é o 0015). O texto original abaixo fica como histórico; onde ele diverge, vale esta seção.

### Confirmado pelo proprietário neste lote

- Nível geral inteiro de 1 a 100. Oito atributos inteiros de 1 a 100, todos começando em 1. Hard skills: Front-end, Back-end, DevOps, IA, QA. Pessoais: Carisma, Humor, Energia (permanentes, separados dos medidores `s.humor` e `s.energia`).
- Origens: Faculdade nível 5 e 10 pontos livres; Bootcamp nível 2 e 4; Autodidata nível 1 e 4.
- XP para o próximo nível = nível atual × 100. XP acumulado para chegar ao nível L = 50 × L × (L − 1); nível 100 = 495.000 (o XP para de acumular aí). Nível inicial da origem começa no zero da faixa (Faculdade 0/500), sem pontos retroativos. XP excedente sobe vários níveis de uma vez.
- Cada transição de nível dá +1 ponto técnico (só hard skills) e +1 livre (qualquer atributo). Saldos nunca negativos; atributo em 100 não debita; nível 100 não gera transição nova; pontos sobrando continuam utilizáveis.
- Orçamento máximo até o nível 100: Faculdade 200, Bootcamp 200, Autodidata 202, contra 792 incrementos possíveis: especializar é obrigatório. Nenhum crédito extra autorizado.
- Ponto atribuído é permanente. Não existe desatribuir, restaurar, reembolso nem respec. Cada ponto pede confirmação; a pré-seleção pode ser cancelada.
- Fluxo: criação e confirmação do personagem como antes → chegada na quitinete (concluída ou pulada) → "Defina suas habilidades" sobre a quitinete escurecida, com relógio e gameplay bloqueados → "Começar carreira" só com o orçamento da origem gasto → jogo. Save salvo no meio volta à distribuição sem repetir a chegada e sem resetar pontos.
- App Evolução: página 2 do celular, painel à esquerda. Estudos continua planejado.
- **Armazenamento (decisão do proprietário, 2026-12-22):** campo novo `GameState.progressao` com os oito atributos. `s.stacks` (0 a 5, com Mobile e Dados) continua intacto, com todos os consumidores atuais, até um lote de efeitos aprovado. Isso substitui o item 1 da "Estratégia de migração" abaixo e reverte, de forma consciente, a alternativa antes rejeitada de um segundo dicionário: as duas coisas não são a mesma escala nem o mesmo conceito (stack de vaga legada × atributo de build), e nenhuma é convertida na outra.
- **Save antigo (decisão do proprietário):** schema 15. Save do schema 14 entra no nível da sua origem, atributos em 1, nenhum ponto e distribuição inicial dada como feita. Não ganha orçamento, dívida nem revê a chegada. Stacks, experiência, saldo e dívidas ficam iguais.
- **Dívida da Faculdade (decisão do proprietário):** continua a regra do código (R$ 300 × 24, escalada pela região) neste lote. A distribuição mostra a dívida real do save. A troca para R$ 1.000 × 60 ([0016](0016-financiamento-e-economia.md)) fica para o lote da economia, com a simulação de 60 meses.

### Implementado (candidato)

- `core/progressao.gd` (`Progressao`): única fonte de XP e alocação. Alocação com ID de operação sequencial ("op-N"): só a próxima é aceita, então duplo toque, replay e reabrir não debitam de novo. XP por ID de evento, uma vez. Nada credita ao abrir tela, carregar ou em `_ready`.
- `Game.atribuir_ponto`, `Game.comecar_carreira`, `Game.conceder_xp`: chamam o domínio e só confirmam depois de gravar o save; se a gravação falhar, desfazem em memória e devolvem falso (a interface não mostra sucesso).
- `ui/evolucao_v1/` (distribuição inicial, linha de atributo, tema) e `scenes/celular/app_evolucao.gd`.
- Nenhuma atividade concede XP. `Game.conceder_xp` só é usado por testes e verificadores.

### Discrepâncias registradas

- O adendo trata como "atuais" os ajustes de entrevista −3 (Bootcamp) e −4 (Autodidata). O código só tem o bônus da Faculdade (`ProcessoSeletivo.impressao_inicial`). Não foram implementados: mudar a fórmula da entrevista está fora deste lote.
- A dívida de R$ 1.000 × 60 aparece no adendo como regra em vigor; no código ainda é a antiga (ver acima).

### Pendências (lote próprio, com aprovação)

Efeito de cada atributo em entrevista (sem alterar os 7 deltas −3..+5, nervoso e thresholds da [0023](0023-entrevista-v2-dialogos.md)), teste técnico, desafios e medidores; fontes e valores de XP de estudo e trabalho ([0018](0018-remoto-e-minigames.md), [0019](0019-estudo-e-banco-de-questoes.md)); transição de `DesafiosTrabalho.aprender` (+1 stack a cada 3 entregas) para não pagar ponto e XP ao mesmo tempo; destino de Mobile e Dados; ajustes −3/−4 na entrevista; dívida de 60 × R$ 1.000.

## Contexto

Comportamento atual, conferido no código em 2026-12-21:

- `GameState.stacks` tem `front`, `back`, `mobile`, `devops` e `dados`, de 0 a 5 (`DesafiosTrabalho.MAX_HABILIDADE = 5`).
- `Catalogo.ORIGENS` dá pontos fixos: Faculdade `back 2, dados 1`; Bootcamp `front 2, back 1`; Autodidata `front 1, back 1, devops 1`. São 3 pontos em todas.
- `DesafiosTrabalho.aprender` soma 1 em `s.trabalho.experiencia[area]` a cada entrega e dá +1 na stack a cada 3.
- Energia, humor e estresse são medidores de 0 a 100 usados por `Consequencias`, pelo rosto e pela jornada.
- Não existe nível geral, XP acumulado, ponto livre nem IA ou QA como habilidade.

## Problema

O jogador não escolhe a própria build, a origem não muda o começo além de 3 pontos e da dívida, e não há como evoluir fora do trabalho. O pedido do proprietário traz oito atributos que não coincidem com as cinco stacks atuais. Se isso for feito sem plano, surgem duas fontes de verdade para habilidade e saves antigos perdem ou ganham pontos.

## Decisão

### Confirmado pelo proprietário

Oito atributos:

| Grupo | Atributo | Uso pretendido |
|---|---|---|
| Hard skill | Frontend | Interface, componentes, layout |
| Hard skill | Backend | APIs, regras de negócio, dados |
| Hard skill | DevOps | Infraestrutura, pipeline, deploy |
| Hard skill | IA | Prompts, agentes, automação |
| Hard skill | QA | Testes, cenários, investigação |
| Pessoal | Carisma | Comunicação e entrevista |
| Pessoal | Humor | Resiliência a situações frustrantes |
| Pessoal | Energia | Capacidade e recuperação |

| Origem | Nível inicial | Pontos de atributo | Ajuste em entrevista | Dívida |
|---|---|---|---|---|
| Faculdade | 5 (confirmado) | 10 (confirmado) | +5 legado mantido até decisão ([0017](0017-recrutamento-entrevista-e-estagio.md)) | R$ 60.000 ([0016](0016-financiamento-e-economia.md)) |
| Bootcamp | 2 (**proposta**) | 4 (confirmado) | −3 (confirmado) | regra atual até decisão ([0016](0016-financiamento-e-economia.md)) |
| Autodidata | 1 (**proposta**) | 4 (confirmado) | −4 (confirmado) | sem dívida |

Também confirmado: subir de nível dá pontos para distribuir, e os atributos pesam em entrevista e trabalho. XP vem de trabalho, estudo e desafios.

O nível do personagem não é senioridade profissional ([0018](0018-remoto-e-minigames.md)).

### Proposta aguardando aprovação

- XP para o próximo nível: nível atual × 100. XP excedente fica. Vários níveis podem subir de uma vez.
- Por nível conquistado: +1 ponto técnico (só hard skills) e +1 ponto livre (qualquer dos oito). Níveis iniciais da origem não dão pontos retroativos; o orçamento da origem já os representa.
- Limite por atributo: 10 no jogo, 5 na criação. Não confundir com o limite legado de 5 das stacks.
- Uma única função no `core/` concede XP, com identificador de origem do evento para não creditar duas vezes. A interface só mostra e pede.
- Valores de referência para balancear (não aprovados): acerto de estudo básico +10, bug simples +20 a 30, funcionalidade +40 a 80, incidente +80 a 150, entrevista aprovada +50.
- Humor e Energia permanentes são atributos de build. Não substituem os medidores `s.humor` e `s.energia`. O efeito previsto é modular ganho, perda ou recuperação desses medidores, com valores a aprovar.

## Estratégia de migração (futura)

Princípios: uma fonte por conceito, nada some, nada é ganho de graça.

1. **Hard skills continuam em `s.stacks`.** `ia` e `qa` entram como chaves novas no mesmo dicionário. `mobile` e `dados` permanecem com valor e consumidores (gerador de vagas, desafios, banco de perguntas, ajuda no teste). Deixam de receber pontos novos só depois de uma decisão de aposentadoria. Não há conversão automática: Mobile não vira Frontend e Dados não vira IA.
2. **Atributos pessoais (Carisma, Humor, Energia) ficam num único campo novo**, separado dos medidores. Não é uma segunda fonte de habilidade técnica.
3. **Nível e XP ficam num campo novo** do `GameState`, com `to_dict`, `from_dict` e um passo em `migrar` no próximo schema livre. Não assumir 15 se a branch tiver avançado.
4. **Save antigo**: mantém stacks e experiência; não ganha pontos de origem de novo; não recebe dívida nova. A fórmula do nível inicial de um save antigo (por exemplo, derivada de `s.trabalho.experiencia`) fica pendente.
5. **`DesafiosTrabalho.aprender`** continua igual até a aprovação da transição. Depois, a contagem a cada 3 entregas pode virar XP, sem as duas recompensas ao mesmo tempo.

## Alternativas consideradas

- **Nível igual a cargo.** Rejeitada: tira a sátira de tarefa acima do cargo e trava a progressão.
- **Novo dicionário com os oito atributos ao lado de `s.stacks`.** Rejeitada: duas fontes de verdade para Frontend, Backend e DevOps.
- **Converter Mobile e Dados à força.** Rejeitada: apaga pontos ganhos e muda vagas existentes.
- **XP e stack por caminhos paralelos.** Rejeitada: inflação de pontos.

## Consequências

A build passa a ser escolha do jogador. O custo é revisar todos os consumidores de habilidade, a criação e o balanceamento de vagas e desafios.

## Dependências

[0016](0016-financiamento-e-economia.md) (dívida de origem), [0017](0017-recrutamento-entrevista-e-estagio.md) (uso em entrevista), [0018](0018-remoto-e-minigames.md) e [0019](0019-estudo-e-banco-de-questoes.md) (fontes de XP), [0003](../0003-persistencia-versionada.md) (schema).

## Compatibilidade

Schema novo obrigatório quando implementar. Saves do schema 14 carregam sem perder stacks, saldo, dívida ou experiência e sem ganhar pontos. Testes de migração antes de gravar.

## Critérios de aceite

- Três origens criam o personagem com nível e pontos corretos e não deixam avançar com alocação inválida.
- Soma, limite, não negatividade, pontos sobrando e vários níveis de uma vez cobertos por teste.
- XP repetido do mesmo evento não credita duas vezes.
- Abrir tela ou carregar save não muda nível nem atributo.
- Save do schema 14 carrega igual.

## Pendências

Nível de Bootcamp e Autodidata, curva de XP, pontos por nível, limites, política de redistribuição, efeito de Humor e Energia permanentes, destino de Mobile e Dados, fórmula de nível para saves antigos, onde fica o painel de evolução (celular ou computador).

## Status

Regras de progressão, armazenamento e migração CONFIRMADAS (2026-12-22). Efeitos em gameplay e fontes de XP PENDENTES. Execução CANDIDATA A ACEITE VISUAL/FUNCIONAL; não aprovada automaticamente.


## Revisão 2026-12-24 — Expediente V2, lote 3

A regra de +1 stack a cada 3 entregas foi descontinuada por decisão do proprietário. `s.stacks` fica congelado com o que cada save já tinha; o XP do trabalho (50 por ponto Fibonacci) é a única recompensa nova. Exceção aprovada: os poderes do minigame usam o maior entre a stack e o atributo correspondente ÷ 20. Teste técnico, Linkadão, entrevistas e fim de jogo continuam lendo só `s.stacks`. Detalhes em [0025](0025-expediente-v2.md).

Ajustes do mesmo dia, depois da revisão do proprietário:

- A distribuição inicial pendente bloqueia o expediente (`Trabalho.agir`, `pode_iniciar`, `Game.acao_trabalho` e a cena de trabalho). Sem "Começar carreira" o jogador não trabalha e não conclui atividade sem XP.
- Adaptadores temporários do minigame, sem conversão e sem equivalência técnica: Mobile lê Front-end ÷ 20; Dados lê IA ÷ 20. Os atributos legados `mobile` e `dados` não viram atributo de Evolução, e o inverso também não.
- Pendência arquitetural: Linkadão, teste técnico e entrevistas precisam passar a ler os atributos de Evolução num lote próprio. Não ficam eternamente dependentes das stacks congeladas. Até essa integração, continuam no comportamento legado.
