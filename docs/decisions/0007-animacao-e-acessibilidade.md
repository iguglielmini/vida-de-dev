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

Caminhada e café do personagem não existem. A digitação e a pose sentada existem no posto de costas, para as aparências que o resolvedor reconhece. O manifesto frontal ainda lista `andar` e `sentar` como nomes previstos da coleção em pé. Os pets da casa e da mudança usam `CompositorPet`. Reduzir movimento congela um quadro significativo da ação do pet e impede o passeio.

## Status

Em uso para piscar, fala e respiração.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0007 |
| Versão de destino | Transversal |
| Status da decisão | EM USO |
| Status de execução | IMPLEMENTADA |
| Aceite visual | PENDENTE para pilotos de expressão, fala e respiração |
| Dependências | 0005 |
| Critérios de aceite | Reduzir movimento e pausa respeitados |
| Pendências | Aceite visual dos pilotos |
| Compatibilidade | Nada entra no save |
