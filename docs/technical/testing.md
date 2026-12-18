# Testes

Execução em 2026-12-18, Godot 4.8, nesta árvore de trabalho. A auditoria de 2026-12-17 tinha 191 testes.

| Comando | Resultado |
|---|---|
| `godot --headless --import` | saiu 0 |
| `godot --headless -s tests/rodar_testes.gd` | 198 testes, 0 falharam |
| `godot --headless -s tests/verificar_regressoes.gd` | 1 falha preexistente: `data PJ usa dia do mês` |
| `python3 tools/validar_paper.py` | não foi reexecutado nesta tarefa; a coleção frontal não mudou |
| `python3 tools/validar_posto_v1.py` | 66 PNGs, saída 0 |
| `tests/verificar_daily.gd` | 0 falhas |
| `tests/verificar_desktop.gd` | 0 falhas |
| `tests/verificar_posto_v1.gd` | 0 falhas, com janela e `--capturas` |
| `tests/verificar_trabalho.gd` | falha preexistente: botões esperados não apareceram e o script acessou `desafio` inexistente na linha 79 |

`tests/test_*.gd` estende `tests/caso_de_teste.gd`. Helpers: `igual` e `verdadeiro`. Uma falha não aborta o arquivo. O runner só carrega arquivos cujo nome começa com `test_`.

`tests/verificar_*.gd` estende `SceneTree` e percorre interface com save isolado. Não contam nos 198. Com janela, `-- --capturas` grava PNG em `/tmp/`. Headless não gera essas imagens.

O validador imprime caminhos obrigatórios ausentes e caminhos preparados sem arquivo. Nesta execução: canvas 128×256, obrigatórios presentes 19/27, coleção aprovada com 544 sprites, saída 0. Os ausentes são os cabelos longos e cacheados no caminho antigo de `prova.json` e os rostos preparados. A coleção aprovada guarda esses cabelos em outro caminho, resolvido por `CatalogoPaper`. Ausência impressa não derruba o validador. Erro de verdade é tamanho, alfa, paleta ou mapa fora do contrato.

Não reuse a contagem 198 depois de adicionar um teste. Rode de novo.

A falha do demonstrativo PJ continua. Não foi corrigida nesta auditoria. Os testes de regra em `tests/test_*.gd` passaram, inclusive calendário e contratação. A falha está na verificação de interface.
