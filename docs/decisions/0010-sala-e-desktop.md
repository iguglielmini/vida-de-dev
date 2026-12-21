# ADR 0010 — Sala do personagem e desktop interativo

## Contexto

O expediente tem minigame, chat e também daily, justificativa e interrupção, em que o rosto importa.

## Problema

Um único modo de tela ou esconde o personagem o tempo todo ou coloca o minigame em cima do corpo.

## Decisão

Quadro e desafio usam `ComputadorTrabalho`. Daily, justificativa, onboarding e interrupção escondem o computador e mostram a sala com `FiguraPersonagem`. No desafio, um recorte pequeno do rosto pode aparecer se houver paper doll. Zlack não anima boca.

## Alternativas

Desenhar o personagem sentado dentro do desktop antes de existir a arte. Foi adiado pelo ADR 0009.

## Consequências

Duas apresentações do mesmo emprego. A regra continua em `core/trabalho.gd`. A troca é da cena, não um segundo estado de jogo.

## Status

Em uso.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0010 |
| Versão de destino | Transversal |
| Status da decisão | EM USO |
| Status de execução | IMPLEMENTADA |
| Aceite visual | Não se aplica |
| Dependências | 0009 |
| Critérios de aceite | Quadro e desafio no desktop; sala nas outras fases |
| Pendências | Nenhuma |
| Compatibilidade | Nenhuma |
