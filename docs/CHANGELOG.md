# Registro

Não há versões de jogo além de `0.1.0` em `project.godot`. As versões abaixo são do schema do save, confirmadas em `GameState.migrar`. Datas de cada schema não estão no código e não são inventadas aqui.

## 2026-12-17 — nova auditoria

A documentação foi conferida de novo contra o código, os PNG e os testes desta árvore.

- Schema continua 13. Paper doll continua 128×256. `FiguraPersonagem` continua o desenho principal.
- Suíte: 191 testes, 0 falharam. Demonstrativo PJ e `verificar_trabalho.gd` continuam falhando. Validador: 544 sprites, saída 0.
- Divergências corrigidas no texto: vagas novas por dia podem ser 4 quando o lugar tem índice 70 ou mais; a criação usa `opcoes_*`, não um método `prontos`; a casa usa `quitinete_vazia.png`; o validador não falha só porque um caminho obrigatório antigo está ausente.
- `ControladorExpressao` lê o catálogo por `load()`, com intervalo padrão se o método ainda não existir. Os parâmetros `rotulo` e `sentado` foram renomeados para não esconder função e variável. Essa correção está na árvore e ainda não está num commit.

## 2026-12-16 — auditoria da documentação

A documentação da raiz e `docs/` passaram a descrever a árvore atual.

- Schema 13, paper doll 128×256, `FiguraPersonagem` como desenho principal.
- `BonecoDev` e `RetratoDev` permanecem para combinação incompleta.
- Expressões, piscar, fala e respiração integrados. Pose sentada de três quartos de costas registrada como direção, não como implementação.
- Suíte: 191 testes, 0 falharam. Regressão de interface: 1 falha, demonstrativo PJ. `verificar_trabalho.gd` falhou. Daily, desktop, celular, calendário e consequências passaram. Validador: 544 sprites.

## Schema, do mais antigo ao atual

| Schema | Conteúdo confirmado no migrador |
|---|---|
| 2 | Personagem, pet, região |
| 3 | Candidaturas e mensagens |
| 4 | Resposta, ghosting, convite |
| 5 | Feed e semente |
| 6 | Proposta e emprego |
| 7 | Banco manual |
| 8 | Jornada e veículos |
| 9 | Daily |
| 10 | Desktop e desafios |
| 11 | Calendário civil e feriados |
| 12 | Saúde e fins de jogo |
| 13 | Aparência normalizada |

## Substituído, e ainda no disco

Paper doll v1, desenho procedural como caminho principal, pose frontal de programar. Nenhum desses é o comportamento atual. Os arquivos legados não foram apagados.
