# Decisões por versão do produto

Complemento do [índice histórico](README.md), que continua sendo a lista completa. Aqui as decisões aparecem agrupadas por versão de destino.

V1, V2 e V3 são versões do produto. Pets V2, Novo Jogo V2.1, Moradias V1.2 e Caminhada V3B.1 são revisões internas de sistema ou asset ([ADR 0014](0014-escopo-e-evolucao-do-jogo.md)).

## Transversal

| ADR | Assunto | Decisão | Execução |
|---|---|---|---|
| [0001](0001-godot-gdscript.md) a [0010](0010-sala-e-desktop.md) | Fundamentos de arquitetura, arte e animação | EM USO | IMPLEMENTADA |
| [0012](0012-melhorias-e-debito-tecnico.md) | Melhorias e débito técnico | PROPOSTA | PLANEJADA |
| [0014](0014-escopo-e-evolucao-do-jogo.md) | Escopo V1, V2, V3 e governança | CONFIRMADA | Não se aplica |

## [V1 — MVP](v1/README.md)

| ADR | Assunto | Decisão | Execução | Aceite |
|---|---|---|---|---|
| [0011](0011-cuidados-pets-v2.md) | Sistema RPG de pets | PROPOSTA | Candidato atual integrado; regras novas planejadas | PENDENTE |
| [0013](0013-linkadao-v1.md) | Linkadão V1: catálogo e app de vagas | PROPOSTA | IMPLEMENTADA como candidato | PENDENTE |
| [0015](v1/0015-progressao-origens-e-atributos.md) | Progressão, origens e atributos | Regras CONFIRMADAS; efeitos PENDENTES | CANDIDATA (Evolução V1) | Aguardando |
| [0016](v1/0016-financiamento-e-economia.md) | Financiamento estudantil | Valor CONFIRMADO, operação PROPOSTA | PLANEJADA | — |
| [0017](v1/0017-recrutamento-entrevista-e-estagio.md) | Entrevista com atributos, origem e estágio | Parte CONFIRMADA, fórmula PROPOSTA | PLANEJADA | — |
| [0018](v1/0018-remoto-e-minigames.md) | Remoto, minigames e senioridade | Escopo CONFIRMADO, modelo PROPOSTO | PARCIAL | PENDENTE |
| [0019](v1/0019-estudo-e-banco-de-questoes.md) | Área de estudos | CONFIRMADA, parâmetros PROPOSTOS | PLANEJADA | — |
| [0020](v1/0020-vida-domestica-e-qualidade-visual.md) | Moradias, mobília, pets e visual | Direção CONFIRMADA, regras PROPOSTAS | PARCIAL | PENDENTE |
| [0023](v1/0023-entrevista-v2-dialogos.md) | Entrevista V2: videochamada e diálogos | Direção e balanceamento CONFIRMADOS | IMPLEMENTADA como candidata | PENDENTE |
| [0024](v1/0024-hud-e-controle-temporal.md) | HUD e controle temporal | CONFIRMADA | IMPLEMENTADA como candidata | PENDENTE |
| [0025](v1/0025-expediente-v2.md) | Expediente V2 | Parâmetros CONFIRMADOS | Lotes 1–3, Videochamada V3 e Kanban candidatos; lote 4 planejado | PENDENTE |

## [V2 — Rede social](v2/README.md)

| ADR | Assunto | Decisão | Execução |
|---|---|---|---|
| [0021](v2/0021-linkadao-rede-social.md) | Feed satírico fictício | Direção CONFIRMADA | PLANEJADA, não iniciar |

## [V3 — Networking](v3/README.md)

| ADR | Assunto | Decisão | Execução |
|---|---|---|---|
| [0022](v3/0022-networking-e-reputacao.md) | Conexões, indicações e reputação | Direção CONFIRMADA | PLANEJADA, não iniciar |

## Como usar antes de implementar

1. Ler o [ADR 0014](0014-escopo-e-evolucao-do-jogo.md).
2. Ver a versão de destino do assunto nesta página.
3. Ler o ADR do domínio e as pendências.
4. Só implementar o que estiver CONFIRMADO e com parâmetros aprovados, na versão aberta.
5. Registrar aceite visual, execução e teste separadamente.
