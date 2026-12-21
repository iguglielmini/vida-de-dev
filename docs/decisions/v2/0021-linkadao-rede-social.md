# ADR 0021 — Linkadão social: feed satírico fictício

| Campo | Valor |
|---|---|
| Identificador | ADR-0021 |
| Versão de destino | V2 |
| Status da decisão | Direção futura CONFIRMADA. Desenho técnico PROPOSTO. Não iniciar. |
| Status de execução | PLANEJADA para depois do MVP |
| Aceite visual | Não se aplica |
| Data | 2026-12-21 |
| Origem | Pacote, onde era o ADR 0020 |
| Relacionados | [0013](../0013-linkadao-v1.md), [0014](../0014-escopo-e-evolucao-do-jogo.md) |

## Contexto

No MVP o Linkadão é só vagas e candidaturas ([0013](../0013-linkadao-v1.md)). O universo pode crescer com sátira de publicações corporativas.

## Problema

Sem registro, o feed social tende a entrar aos poucos no MVP, com campos de save e telas antes da hora.

## Decisão

Na V2, uma seção de feed separada das vagas:

- Publicações de NPCs, coaches e gurus de tecnologia.
- Pérolas de recrutadores (exemplo: dez anos de experiência para estágio).
- Memes corporativos e posts ligados a acontecimentos da partida.
- Curtidas, comentários e reações.

Conteúdo original, fictício e satírico. Sem posts reais, pessoas reais, dados de rede social real, logos ou interface copiada.

O feed não dá XP, não muda chance de contratação, não cria conexões nem reputação. Isso é V3.

## Proposta aguardando aprovação (só na V2)

Catálogo local de conteúdo, geração e repetição, persistência de reações, moderação do conteúdo, navegação entre feed e vagas.

## Alternativas consideradas

- **Feed no MVP.** Rejeitada por escopo.
- **Engajamento como requisito de vaga.** Adiada para avaliação na V3.

## Consequências

Mais personalidade e longevidade. Exige conteúdo, interface e controle de repetição.

## Dependências

V1 aprovada. [0013](../0013-linkadao-v1.md).

## Compatibilidade

Nada criado no MVP: sem entidade, campo, tela ou endpoint de feed.

## Critérios de aceite (futuros)

Feed e vagas navegáveis sem perder candidatura; posts claramente fictícios; nenhum efeito na carreira; saves anteriores intactos.

## Pendências

Nome da seção, conteúdo, tipos de interação, persistência.

## Status

PLANEJADO para V2. Não iniciar.
