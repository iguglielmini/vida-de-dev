# V1 — MVP jogável

Objetivo: fechar o ciclo criar → estudar → procurar vaga → entrevistar → trabalhar → ganhar XP e salário → melhorar a vida. Sem feed social e sem networking.

Direção de escopo: [ADR 0014](../0014-escopo-e-evolucao-do-jogo.md). A prioridade visual de 2026-12-19 continua valendo; nada abaixo autoriza começar código.

## Mapa de escopo

Situação conferida no código em 2026-12-21.

| Área | Meta V1 | Situação atual | ADR |
|---|---|---|---|
| Personalização | Personagem, pet, nome, prévia viva | Integrado como candidato (Novo Jogo V2.1) | [0005](../0005-paper-doll.md), [0020](0020-vida-domestica-e-qualidade-visual.md) |
| Formação | Faculdade, Bootcamp, Autodidata com nível e pontos | Origens com nível e pontos livres (5/10, 2/4, 1/4) e a dívida antiga; candidato Evolução V1 | [0015](0015-progressao-origens-e-atributos.md) |
| Atributos | Oito atributos distribuíveis | Oito atributos 1–100 em `progressao` (candidato); stacks legadas 0–5 intactas | [0015](0015-progressao-origens-e-atributos.md) |
| XP e níveis | Nível geral, XP, pontos por nível | Curva e pontos no domínio (candidato); nenhuma fonte de XP ligada; +1 stack a cada 3 entregas segue | [0015](0015-progressao-origens-e-atributos.md) |
| Linkadão | Vagas, filtros, detalhe, candidatura | Integrado como candidato | [0013](../0013-linkadao-v1.md) |
| Empresas | Fictícias e satíricas | 60 no catálogo, 37 jogáveis, efeitos só narrativos | [0013](../0013-linkadao-v1.md) |
| Teste e entrevista | Atributos e ajuste de origem | Entrevista V2 por diálogos candidata (7 respostas, −3 a +5); sem atributos; Faculdade +5 | [0017](0017-recrutamento-entrevista-e-estagio.md), [0023](0023-entrevista-v2-dialogos.md) |
| Contratação | CLT, PJ, estágio | CLT e PJ implementados; estágio planejado | [0017](0017-recrutamento-entrevista-e-estagio.md) |
| Trabalho remoto | Jornada em casa com minigames | Regra remota e expediente implementados; posto na moradia candidato | [0018](0018-remoto-e-minigames.md) |
| Minigames | Frontend, Backend, DevOps, IA, QA | Existem front, mobile, back, devops, dados; IA e QA planejados | [0018](0018-remoto-e-minigames.md) |
| Estudos | Plataforma fictícia com XP | Não existe; banco de 69 perguntas sem IA e QA | [0019](0019-estudo-e-banco-de-questoes.md) |
| Economia | Salário, contas, dívida | Banco e contas manuais implementados | [0016](0016-financiamento-e-economia.md) |
| Financiamento | Faculdade R$ 1.000 × 60 | Código usa 30.000 × 24 escalado por região | [0016](0016-financiamento-e-economia.md) |
| Moradias | Quitinete, apartamento, casa | Quitinete jogável; outras no laboratório | [0020](0020-vida-domestica-e-qualidade-visual.md) |
| Mobília | Melhorias com efeito | Níveis só visuais; sem compra | [0020](0020-vida-domestica-e-qualidade-visual.md) |
| Pets | Companhia e cuidado | Candidato integrado; regras novas propostas | [0011](../0011-cuidados-pets-v2.md) |
| Qualidade de vida | Energia, humor, estresse | Implementados com finais | [0015](0015-progressao-origens-e-atributos.md) |
| Publicação | Android e iOS | Sem preset de exportação | [0012](../0012-melhorias-e-debito-tecnico.md) |

Presencial, híbrido, transporte, garagem, saúde e finais continuam.

## Ordem sugerida dos lotes

| Lote | Resultado | Condição para começar |
|---|---|---|
| V1.0 | Fechar aceites visuais em fila (celular, moradia, Linkadão, pets) | Prioridade visual atual |
| V1.1 | Aprovar parâmetros de 0015 e 0016 | Decisão do proprietário |
| V1.2 | Atributos, nível, XP e alocação no Novo Jogo; migração | V1.1 aprovado |
| V1.3 | Área de estudos | V1.2 pronto; parâmetros de 0019 aprovados |
| V1.4 | Entrevista com atributos, estágio, minigames de IA e QA | V1.2 pronto; 0017 e 0018 aprovados |
| V1.5 | Mudança de moradia e upgrades mínimos, QA ponta a ponta, exportação | 0020 aprovado |

Rótulos de planejamento, não versões publicadas nem nomes de asset.

## Critérios de saída do MVP

- Criar personagem e pet com nome válido, origem e atributos coerentes; save antigo carrega sem regressão.
- Ciclo completo sem conteúdo de V2 ou V3.
- Dinheiro e XP idempotentes; dívida da Faculdade com 60 parcelas.
- Nível, cargo e dificuldade independentes.
- Sem sobreposição de celular, HUD e popups; fallback honesto sem pose aprovada.
- Pausa, reduzir movimento, toque e teclado, aparelhos-alvo.
- Testes de unidade, regressão, migração, economia e persistência rodados de verdade, com capturas reais e aceite do proprietário.

## ADRs desta versão

- [0015 — Progressão, origens e atributos](0015-progressao-origens-e-atributos.md)
- [0016 — Financiamento e economia](0016-financiamento-e-economia.md)
- [0017 — Recrutamento, entrevista e estágio](0017-recrutamento-entrevista-e-estagio.md)
- [0018 — Remoto e minigames](0018-remoto-e-minigames.md)
- [0019 — Estudo e banco de questões](0019-estudo-e-banco-de-questoes.md)
- [0020 — Vida doméstica e qualidade visual](0020-vida-domestica-e-qualidade-visual.md)
- [0023 — Entrevista V2: videochamada e diálogos](0023-entrevista-v2-dialogos.md) (revisão da entrevista do MVP; os atributos do lote V1.4 continuam no 0017)
- [0024 — HUD e controle temporal](0024-hud-e-controle-temporal.md)
- [0025 — Expediente V2](0025-expediente-v2.md)

ADRs anteriores que também servem à V1 e ficam na raiz: [0011 — Pets](../0011-cuidados-pets-v2.md), [0012 — Débito técnico](../0012-melhorias-e-debito-tecnico.md), [0013 — Linkadão V1](../0013-linkadao-v1.md).
