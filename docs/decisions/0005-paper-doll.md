# ADR 0005 — Paper doll e FiguraPersonagem

## Contexto

O primeiro personagem era desenhado por código em `BonecoDev`. A coleção aprovada passou a ser PNG em camadas.

## Problema

Um único desenhador procedural não acompanha sexo, corpo, altura, roupa, cabelo, barba, óculos, expressão e respiração sem deformar a arte.

## Decisão

`FiguraPersonagem` é o componente das cenas. Se a combinação tem os PNG obrigatórios, ela usa `PaperDoll` no canvas 128×256, com pés em (64, 244). Combinação incompleta continua em `BonecoDev`. A criação usa `RetratoDev` nesse caso. `paper/v1/` permanece no disco e não é o renderizador.

## Alternativas

Substituir o PNG por geometria foi rejeitado. Escalar o sprite para simular altura foi rejeitado. Apagar o `BonecoDev` quebraria saves e NPCs sem paper doll, como o cabelo `baguncado`.

## Consequências

A ordem e as âncoras vêm de `prova.json`. `Aparencia.CAMADAS` descreve o contrato antigo e não manda no compositor. Altura desloca só a cabeça e os acessórios da cabeça.

## Status

Em uso.
