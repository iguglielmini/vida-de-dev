# Arquitetura

Vida de Dev separa regra e apresentação.

```mermaid
flowchart LR
  cena[Cena ou app] --> game[Game autoload]
  game --> core[core: função pura]
  core --> state[GameState]
  core --> eventos[Array de eventos]
  eventos --> game
  game --> sinal[sinal evento]
  sinal --> cena
  game --> save[SaveSystem]
```

- `core/` não instancia nó, não lê autoload e não desenha.
- `Game` guarda o `GameState` da partida, avança o relógio e republica eventos.
- A cena decide o que mostrar. Ela não recalcula salário, nota de entrevista ou dia útil.
- O desenho do personagem é `FiguraPersonagem`. A aparência permanente mora no dicionário `personagem`. Expressão, quadro da boca, respiração e o quadro do posto de costas são estados visuais temporários.

## Autoloads

Ordem em `project.godot`:

| Nome | Arquivo | Função |
|---|---|---|
| Settings | `autoload/settings.gd` | Reduzir movimento, volumes, tela cheia, velocidade do relógio. `user://config.cfg` |
| SaveSystem | `autoload/save_system.gd` | `user://save.json` |
| UiTheme | `autoload/ui_theme.gd` | Tema pixelado. Fontes com `load()` |
| Transicao | `autoload/transicao.gd` | Troca de cena com fade |
| Game | `autoload/game.gd` | Partida, relógio, velocidades, motivos de pausa, sinais, atalhos de regra |
| Som | `autoload/som.gd` | Trilha, ambiente e efeitos. Volumes em `Settings` |

## Catálogos e dados

- `Catalogo` guarda pets, origens, regiões, recrutadores e chefes. `CatalogoPets` resolve a textura, o `SpriteFrames` e as ações visuais da raça. `NecessidadesPet` guarda os déficits no save. A cena decide com `ComportamentoPetV2` e desenha com `CompositorPet`.
- `CatalogoPaper` resolve os PNG da coleção aprovada. `ContratoPersonagem` lê `prova.json`.
- `GeradorVagas` monta o feed a partir da semente do save.
- `BancoPerguntas` lê `data/perguntas.json` e `data/entrevista.json`. Esses JSON saem de `tools/gerar_perguntas.py` e `tools/gerar_entrevista.py`. `data/entrevista.json` ficou para rollback.
- `DialogoEntrevista` lê e valida `data/entrevista_v2/dialogos.json`, monta a sessão da entrevista V2 em memória, aplica a escolha e registra pelo `ProcessoSeletivo`. A cena só desenha. Ver ADR 0023.
- `tools/validar_paper.py` confere canvas, alfa e paleta. Não desenha personagem.

A regra devolve evento. A cena escolhe o rosto com `Expressoes` e desenha com `FiguraPersonagem`. A regra não conhece o paper doll.

## O que não existe

Não há servidor, banco externo, C# nem plugin de animação de esqueleto. Os barramentos `Musica` e `Efeitos` existem em `Settings`. `Som` toca a trilha do título, o ambiente do expediente e os efeitos autorizados.
