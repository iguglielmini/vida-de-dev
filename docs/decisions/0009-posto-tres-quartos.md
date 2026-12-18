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

O pacote V1 existe para dois presets. A sala mostra a estação quando a aparência coincide e a conversa não está na tela. Aparência divergente continua em pé, com respiração. O desktop interativo continua separado, como no ADR 0010. Não documente os 72 conjuntos como se tivessem essa pose.

## Status

Piloto integrado para dois presets. Expansão e aceite visual formal pendentes.
