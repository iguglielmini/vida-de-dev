# Testes

Execução em 2026-12-19, Godot 4.8, nesta árvore de trabalho, depois da integração candidata dos pets V2.

Baseline imediatamente anterior, na mesma árvore, antes de editar os pets: 215 testes, 0 falharam.

| Comando | Resultado |
|---|---|
| `godot --headless --import` | saiu 0 |
| `godot --headless -s tests/rodar_testes.gd` | 221 testes, 0 falharam |
| `godot --headless -s tests/verificar_pets_v2.gd` | 0 falhas |
| `godot --headless -s tools/verificar_assets_pets_v2.gd` | 18 PNGs, 0 falhas |
| `godot --headless -s tests/verificar_menu_inicial_v2.gd` | 0 falhas |
| `godot --headless -s tests/verificar_regressoes.gd` | 0 falhas |
| `python3 tools/validar_paper.py` | 544 sprites, obrigatórios 27/27, saída 0 |
| `python3 tools/validar_pets_v2.py` | 18 PNGs, 9 pares, saída 0 |
| `python3 tools/validar_menu_inicial_v2.py` | 30 PNGs, 7 camadas, 3 trilhas, saída 0 |
| `python3 tools/validar_posto_v1.py` | 66 PNGs, saída 0 |
| `python3 tools/validar_posto_v2a.py` | 240 PNGs, saída 0, mobília V1 com hash idêntico |
| `python3 tools/validar_posto_v2.py` | 2328 PNGs, saída 0, 6 hashes de mobília V1 |
| `python3 tools/validar_cabelos_frontais_v2.py` | 16 PNGs, saída 0 |
| `tests/verificar_daily.gd` | 0 falhas |
| `tests/verificar_desktop.gd` | 0 falhas |
| `tests/verificar_posto_v1.gd` | 0 falhas |
| `tests/verificar_posto_v2a.gd` | 0 falhas |
| `tests/verificar_posto_v2.gd` | 0 falhas |
| `tests/verificar_trabalho.gd` | 0 falhas |

`tests/test_*.gd` estende `tests/caso_de_teste.gd`. Helpers: `igual` e `verdadeiro`. Uma falha não aborta o arquivo. O runner só carrega arquivos cujo nome começa com `test_`.

`tests/verificar_*.gd` estende `SceneTree` e percorre interface com save isolado. Não contam nos 221. Com janela, `-- --capturas` grava PNG em `/tmp/`. Headless não gera essas imagens.

O validador do paper doll imprime caminhos preparados sem arquivo. Nesta execução: canvas 128×256, obrigatórios presentes 27/27, coleção aprovada com 544 sprites, saída 0. Os preparados ausentes são olhos, sobrancelhas, bocas e `bigodes/m_curto.png`. Ausência de preparado não derruba o validador.

Não reuse a contagem 221 depois de adicionar um teste. Rode de novo.

Capturas com janela dos pets: `godot -s tests/verificar_pets_v2.gd -- --capturas`. Arquivos em `/tmp/pets-v2-*.png`. Cópias em `_arquivo_local/relatorios_validacao/pets_v2/`. Capturas do menu: `godot -s tests/verificar_menu_inicial_v2.gd -- --capturas`. Arquivos em `/tmp/menu-inicial-v2-*.png`. Cópias em `_arquivo_local/relatorios_validacao/menu_inicial_v2/`.
