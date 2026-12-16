# ADR 0006 — Arte externa e máscara de cor

## Contexto

Personagens, expressões e a respiração chegaram em ZIP com manifesto, produzidos fora do Godot.

## Problema

Recolorir no shader ou redesenhar no código altera a arte aprovada e dificulta a troca de um pacote.

## Decisão

A produção artística entrega PNG e JSON. O código importa, compõe e testa. A recoloração usa o mapa irmão: verde 0 copia o pixel, e os outros verdes são degraus. Sem cor escolhida, o PNG original permanece.

## Alternativas

Gerar corpo em GDScript foi suspenso. Editar o pixel aprovado para encaixar uma camada foi rejeitado.

## Consequências

PNG novo precisa de importação sem compressão destrutiva e sem `fix_alpha_border`. Opção sem arquivo não aparece. Aprovação visual é um passo próprio, depois do teste automático.

## Status

Em uso.
