# ADR 0004 — Celular como menu central

## Contexto

O jogador vive numa quitinete e precisa de vagas, mensagens, banco, expediente, garagem, agenda e saúde sem uma árvore de menus de desktop.

## Problema

Um menu separado da casa pararia o relógio ou esconderia o lugar onde o personagem está.

## Decisão

O celular abre por cima da cena. O relógio continua. Apps prontos: Linkadão, Expediente, Garagem, Mensagens, Empregos, Banco, Agenda e Saúde. Mochila, Imóveis, Casa e AbreFácil aparecem desligados.

## Alternativas

Um HUD com todos os botões na casa apertaria a tela de 844×390.

## Consequências

App novo cabe em 548×204. Ação de jogo continua em `core/`. O celular só chama `Game`.

## Status

Em uso.
