# ADR 0002 — Regras puras e eventos

## Contexto

Carreira, banco, expediente e saúde precisam de teste sem abrir cena.

## Problema

Misturar nó e regra torna o teste dependente do editor e espalha a mesma conta em várias telas.

## Decisão

`core/` expõe funções estáticas. Elas recebem `GameState` e devolvem `Array[String]`. `Game` aplica a função, grava quando a ação pede e emite `evento`. A cena escuta `evento` e `tempo_mudou`.

## Alternativas

Sinais tipados por regra aumentariam o acoplamento. Chamar a cena de dentro de `core/` quebraria o teste headless.

## Consequências

Um evento novo precisa de ouvinte, ou não aparece. Não há enumeração central. `core/` não lê autoload.

## Status

Em uso.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0002 |
| Versão de destino | Transversal |
| Status da decisão | EM USO |
| Status de execução | IMPLEMENTADA |
| Aceite visual | Não se aplica |
| Dependências | 0001 |
| Critérios de aceite | Regras novas em `core/` sem nós nem autoloads, com teste |
| Pendências | Nenhuma |
| Compatibilidade | Funções novas seguem o mesmo contrato |
