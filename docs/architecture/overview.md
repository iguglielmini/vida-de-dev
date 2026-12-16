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
- O desenho do personagem é `FiguraPersonagem`. A aparência permanente mora no dicionário `personagem`. Expressão, quadro da boca e respiração são estados visuais temporários.

## Autoloads

Ordem em `project.godot`:

| Nome | Arquivo | Função |
|---|---|---|
| Settings | `autoload/settings.gd` | Reduzir movimento, volumes, tela cheia. `user://config.cfg` |
| SaveSystem | `autoload/save_system.gd` | `user://save.json` |
| UiTheme | `autoload/ui_theme.gd` | Tema pixelado. Fontes com `load()` |
| Transicao | `autoload/transicao.gd` | Troca de cena com fade |
| Game | `autoload/game.gd` | Partida, relógio, sinais, atalhos de regra |

## O que não existe

Não há servidor, banco externo, C# nem plugin de animação de esqueleto. Não há arquivos de áudio no repositório. Os barramentos `Musica` e `Efeitos` existem em `Settings`, sem trilha nem efeito sonoro associados.
