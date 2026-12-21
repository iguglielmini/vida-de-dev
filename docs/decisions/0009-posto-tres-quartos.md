# ADR 0009 — Posto de trabalho em três quartos de costas

## Contexto

A coleção atual mostra o personagem em pé, de frente. Houve uma pose frontal de programar.

## Problema

A pose frontal de programar foi reprovada. O jogador precisa ver monitor e código quando o personagem trabalha, sem abandonar a identidade da coleção.

## Decisão

A próxima pose de trabalho será o personagem sentado, de três quartos de costas, com monitor e código visíveis. Ela não será desenhada em código nem simulada com a pose em pé.

## Alternativas

Manter a pose frontal reprovada. Usar só o desktop e esconder o corpo durante todo o expediente. As duas ficam de fora: a primeira foi reprovada e a segunda já não vale nas cenas de conversa, que mostram o corpo.

## Consequências

O V1 existe para dois presets. O V2A acrescenta oito presets de camiseta e reusa a mobília e o compositor do V1. O V2 acrescenta as 72 geometrias, cabelos e acessórios com arquivo, no mesmo resolvedor e no mesmo compositor. Os 10 defaults legados continuam nos sprites aprovados. A sala mostra a estação quando a aparência tem pose e a conversa não está na tela. Aparência sem arte continua em pé, com respiração. O desktop interativo continua separado, como no ADR 0010.

## Status

Aprovado pelo proprietário em 2026-12-19 para as 72 geometrias. Os 10 defaults do V1 e do V2A permanecem.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0009 |
| Versão de destino | Transversal |
| Status da decisão | EM USO |
| Status de execução | IMPLEMENTADA |
| Aceite visual | APROVADO em 2026-12-19 para 72 geometrias |
| Dependências | 0005, 0010 |
| Critérios de aceite | Posto de costas nas 72 geometrias |
| Pendências | Cabelo `baguncado`, `cavanhaque`, barba feminina |
| Compatibilidade | 10 defaults antigos preservados |
