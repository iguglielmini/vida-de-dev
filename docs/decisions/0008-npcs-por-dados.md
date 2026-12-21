# ADR 0008 — NPCs por dados

## Contexto

Entrevista, chefia e expediente repetiriam o mesmo rosto se cada papel fosse uma cena desenhada à mão.

## Problema

Um NPC fixo quebra a sátira e impede variar o efeito de jogo.

## Decisão

Recrutadores, chefes e colegas são listas com aparência, falas e efeito. `Aparencia.gerar_npc` sorteia dentro dos ids. O paper doll entra quando a combinação tem arquivo. Ids sem arte, como `baguncado`, ficam no `BonecoDev`.

## Alternativas

Um único entrevistador e um único chefe foram o estado anterior e foram substituídos.

## Consequências

Personagem novo é um dicionário, não uma cena. Cliente existe como papel de aparência e não tem cena de diálogo.

## Status

Em uso.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0008 |
| Versão de destino | Transversal |
| Status da decisão | EM USO |
| Status de execução | IMPLEMENTADA |
| Aceite visual | Não se aplica |
| Dependências | 0005 |
| Critérios de aceite | NPCs sorteados dentro dos ids |
| Pendências | Ids sem arte em fallback |
| Compatibilidade | Novos NPCs entram por dados |
