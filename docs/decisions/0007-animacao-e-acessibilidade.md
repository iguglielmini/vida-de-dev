# ADR 0007 — Animações independentes e reduzir movimento

## Contexto

Piscar, fala e respiração chegaram em pacotes separados da expressão emocional.

## Problema

Um único clipe por personagem misturaria boca, pálpebra, peito e o save. Vários personagens na mesma cena não podem piscar juntos.

## Decisão

`ControladorExpressao` tem três relógios: emoção, quadro do rosto e respiração. Piscar ganha da fala e a fala retoma. A respiração só troca corpo e roupa e sobe a cabeça 1 px. Nada disso entra no save. `reduzir_movimento` mostra a expressão atual e o corpo base. A pausa e a saída da árvore param o processamento.

## Alternativas

Tween de `scale` para simular respiração foi rejeitado. Gravar o quadro no save foi rejeitado.

## Consequências

Caminhada, digitação e a pose sentada não existem. O manifesto ainda lista `andar` e `sentar` como nomes previstos.

## Status

Em uso para piscar, fala e respiração.
