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
