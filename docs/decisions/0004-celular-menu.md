# ADR 0004 — Celular como menu central

## Contexto

O jogador vive numa quitinete e precisa de vagas, mensagens, banco, expediente, garagem, agenda e saúde sem uma árvore de menus de desktop.

## Problema

Um menu separado da casa pararia o relógio ou esconderia o lugar onde o personagem está.

## Decisão

O celular abre por cima da cena. O relógio continua. Apps prontos: Linkadão, Expediente, Garagem, Mensagens, Empregos, Banco, Agenda e Saúde. Mochila, Imóveis, Casa e AbreFácil aparecem desligados.

A integração candidata V3 usa home vertical e apps em paisagem, sem mudar os IDs. `vagas` é o Linkadão. `empregos` é Contratos. Estudos e Evolução não têm rota no MVP.

## Alternativas

Um HUD com todos os botões na casa apertaria a tela de 844×390.

## Consequências

App novo cabe em 548×204. Ação de jogo continua em `core/`. O celular só chama `Game`.

## Status

Em uso.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0004 |
| Versão de destino | Transversal |
| Status da decisão | EM USO |
| Status de execução | IMPLEMENTADA |
| Aceite visual | PENDENTE para o Celular V4 candidato (V3 paisagem reprovado, só rollback); ver `docs/art/production/celular-v4-integracao.md` |
| Dependências | 0002 |
| Critérios de aceite | Apps abrem por cima da cena sem parar o relógio |
| Pendências | Apps Mochila, Imóveis, Casa e AbreFácil desligados |
| Compatibilidade | App novo entra no mesmo celular |
