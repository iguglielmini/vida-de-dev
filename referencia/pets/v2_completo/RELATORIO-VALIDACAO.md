# Relatório — Pets V2 completo

Status: candidato isolado. O jogo original não estava disponível nesta árvore.

| Verificação executada | Resultado |
|---|---|
| Python validar_pets_v2_completo.py | 18 estáticos, 183 animados, 76 estados e 195 entradas; saída 0 |
| Comparação com manifesto anterior | todas as 68 animações preservadas; 167 PNGs animados anteriores por SHA-256 |
| Godot 4.8 stable import headless | saída 0 |
| verificar_assets_pets_v2.gd | 18 PNGs importados, 0 falhas |
| verificar_assets_pets_v2_completo.gd | 76 estados, 195 entradas, 0 falhas |
| verificar_comportamentos_pets_v2.gd | 96 verificações, 0 falhas |
| verificar_demo_pets_v2.gd | 28 verificações, 0 falhas |
| Inicialização headless do laboratório após correção de nós órfãos | saída 0 |

Não são 124 testes da suíte real; são verificações do módulo/laboratório independentes. Baseline informado pelo usuário no jogo real: 233 testes (confirmar na integração). PNG e GIF do sono são composições dos assets; não são capturas do jogo. O módulo em GDScript oferece implementação de referência de necessidades, estados, tokens de rota/consumo e sinais. Não conhece o schema, estoque, regras de economia, mapa, colisões ou clock real do jogo. Taxas, limites e alívios são proposta configurável; integração e balanceamento precisam de revisão. O helper de rota não é pathfinding. Áudio e animação humana de mão não foram introduzidos. Arte e comportamento reais ainda aguardam aceite.
