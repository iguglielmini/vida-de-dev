---
name: game-architecture
description: Use quando uma tarefa do Vida de Dev mexe em core/, autoloads, GameState, save, migração de schema, sinais tempo_mudou/evento, pausa e relógio em Game, ou quando é preciso decidir onde uma regra nova mora (core, autoload, cena ou ui).
---

# Arquitetura do Vida de Dev

## Princípio

A regra mora em `core/`, o estado mora em `GameState`, a cena só lê e reage. Preserve essa forma. Mudança de arquitetura é decisão de ADR, não efeito colateral de uma tarefa.

## Responsabilidades

- Dizer onde cada código novo mora e qual contrato ele respeita.
- Guardar o save: campo novo, migração, `SCHEMA_VERSION`.
- Guardar as fontes únicas: `Game` (pausa, velocidade, `atribuir_ponto`, `conceder_xp`), `Progressao`, `NecessidadesPet`, `CompositorPet`, `CompositorMoradia`, `PostoV1`, `CatalogoPaper`.
- Barrar segunda fonte de verdade, relógio paralelo, inventário paralelo, compositor duplicado.

Não é desta skill: sintaxe e armadilhas de GDScript (`godot-agent-skills:godot-gdscript`), padrões genéricos de cena e autoload (`godot-agent-skills:godot-architecture`), desenho de testes (`game-qa`).

## Quando acionar

- Regra nova ou alterada em `core/*.gd`.
- Campo novo em `GameState`, `to_dict`, `from_dict`, `migrar`.
- Novo autoload, novo sinal, nova forma de cena falar com `Game`.
- Dúvida "isto vai em core ou na cena?".

Não acione para ajuste puramente visual de uma cena que não toca estado.

## Fontes de verdade (leia o código, não a memória)

| Assunto | Arquivo |
|---|---|
| Versão do save | `core/game_state.gd` (`SCHEMA_VERSION`; hoje 15, alguns docs ainda dizem 14) |
| Ordem dos autoloads | `project.godot` `[autoload]` |
| Sinais e pausa | `autoload/game.gd` (`tempo_mudou`, `evento`, `controle_temporal_mudou`, `pausar`, `retomar`) |
| Persistência | `autoload/save_system.gd`, `docs/architecture/persistence.md` |
| Eventos | `docs/architecture/event-flow.md` |
| Escopo permitido | `docs/decisions/0014-escopo-e-evolucao-do-jogo.md`, `docs/decisions/README-RELEASES.md` |

## Contratos que não mudam sem ADR

- `core/`: funções estáticas. `GameState` entra, `Array[String]` de eventos sai. Sem `Node`, cena ou autoload.
- Autoloads, nesta ordem: `Settings`, `SaveSystem`, `UiTheme`, `Transicao`, `Game`, `Som`. `BeckettRuntime` é do addon de desenvolvimento.
- Cena lê `Game.state`, reage a `tempo_mudou` e `evento`, chama métodos de `Game`. Não escreve em `progressao` nem em `pet.necessidades` direto.
- Dinheiro em centavos (`int`), formatado só na interface com `Finance`.
- JSON devolve `float`: `int()` ao ler.
- Em autoload, `load()`, nunca `preload()`. `ControladorExpressao` lê `CatalogoPaper` com `load()`.
- Expressão, piscar, fala, respiração, chegada, velocidade do tempo: fora do save.

## Fluxo

1. Leia ADR 0014 e o ADR do domínio. Sem decisão CONFIRMADA com parâmetros na versão aberta, pare e pergunte. V2 (rede social) e V3 (networking) não ganham campo, tela nem dado.
2. Localize a fonte única existente do assunto (`grep -rn` pelo nome do domínio em `core/` e `autoload/`). Estenda-a. Não crie outra.
3. Escreva o teste em `tests/test_<dominio>.gd` antes da regra (`superpowers:test-driven-development`).
4. Implemente em `core/`. Exponha à cena por um método de `Game` se precisar gravar.
5. Campo novo no save: `to_dict`, `from_dict`, passo em `migrar`, `SCHEMA_VERSION` + 1, teste de migração a partir do schema anterior.
6. Rode a suíte e o `verificar_*` da área (`game-qa`).
7. Atualize `docs/architecture/`, o doc do domínio, roadmap e, se mudou para outro agente, `AGENTS.md` e `CLAUDE.md`.

## Validação

```bash
godot --headless --import
godot --headless -s tests/rodar_testes.gd
godot --headless -s tests/verificar_regressoes.gd
```

Pronto quando: suíte com 0 falhas e contagem nova registrada, save antigo carrega, nenhum `core/*.gd` referencia nó ou autoload, documentação bate com o código.

## Erros comuns

| Erro | Correção |
|---|---|
| Ler o schema do README | Ler `SCHEMA_VERSION` em `core/game_state.gd` |
| Guardar estado visual no save | Estado visual vive no nó e some ao sair da árvore |
| `preload()` em autoload | `load()` |
| `:=` com retorno `Variant` | Tipo explícito |
| Divisão inteira com aviso | `>> 1`, `int(x / n.0)` ou `@warning_ignore` |
| Contador próprio de tempo numa cena | Usar `Game` e `tempo_mudou`; pausa por motivo em `Game.pausar` |
| Atributo novo "para o bônus do pet" | Não existe sem ADR; `s.stacks` e os oito de `progressao` são o catálogo |
