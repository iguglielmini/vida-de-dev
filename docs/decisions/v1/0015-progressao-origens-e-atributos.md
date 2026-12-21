# ADR 0015 — Progressão RPG: origens, atributos, XP e níveis

| Campo | Valor |
|---|---|
| Identificador | ADR-0015 |
| Versão de destino | V1 |
| Status da decisão | Oito atributos e valores da Faculdade, do Bootcamp e do Autodidata marcados abaixo: CONFIRMADOS. Curva de XP, pontos por nível, limites e migração: PROPOSTOS. |
| Status de execução | PLANEJADA. Não há XP nem nível geral no código. |
| Aceite visual | Não se aplica até haver tela |
| Data | 2026-12-21 |
| Origem | Pacote, onde era o ADR 0014 |
| Relacionados | [0003](../0003-persistencia-versionada.md), [0014](../0014-escopo-e-evolucao-do-jogo.md), [0016](0016-financiamento-e-economia.md), [0017](0017-recrutamento-entrevista-e-estagio.md), [0018](0018-remoto-e-minigames.md), [0019](0019-estudo-e-banco-de-questoes.md) |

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

Decisão parcialmente CONFIRMADA; parâmetros PROPOSTOS. Execução PLANEJADA.
