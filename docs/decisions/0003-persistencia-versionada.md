# ADR 0003 — Persistência versionada

## Contexto

O save é um JSON em `user://save.json`. O jogo já passou por feed, contratação, banco, expediente, daily, desktop, calendário, saúde e aparência.

## Problema

Um campo novo ou um formato novo não pode invalidar a partida de quem já jogou.

## Decisão

`SCHEMA_VERSION` e `GameState.migrar` sobem um degrau por formato. Cada passo preenche o que faltava e evita punição retroativa. Leitura de campo opcional usa padrão. Números do JSON viram `int`.

## Alternativas

Descartar save antigo foi rejeitado depois de uma candidatura sem `convite_em` quebrar a carga.

## Consequências

A versão atual é 14. Animação, rota e ação transitória do pet não entram no save. Os déficits do pet entram e têm passo de migração. Campo novo sem passo de migração é defeito.

## Status

Em uso.
