# Vida de Dev: guia operacional

Jogo em Godot 4.8 com GDScript. O código, os assets integrados e os testes são a fonte da verdade. Este arquivo é o resumo operacional. O contexto completo para agentes está em `AGENTS.md`. O detalhe está em `docs/`.

## Regra permanente

Sempre que uma funcionalidade for implementada, modificada, removida ou substituída, atualize a documentação correspondente na mesma tarefa.

Nenhuma implementação está concluída se código e documentação divergirem. Ao terminar, confira código, assets integrados, testes executados, documentação, roadmap e pendências. A implementação atual prevalece sobre qualquer texto anterior.

Não documente plano como se estivesse pronto. Asset no disco não significa integração, teste ou aprovação visual.

Pacote novo entra em `_arquivo_local/pacotes/recebidos/` e, depois de integrado, em `_arquivo_local/pacotes/importados/`. Nenhum ZIP fica na raiz. Texto de integração fica em `docs/art/production/`. Prévia fica em `referencia/`. Sprite usado pelo jogo fica em `assets/`. Relatório e temporário ficam em `_arquivo_local/`. Não sobrescreva arte aprovada sem autorização.

## Comandos

```bash
godot --headless --import
godot --headless -s tests/rodar_testes.gd
godot --headless -s tests/verificar_regressoes.gd
python3 tools/validar_paper.py
```

Capturas com janela: `godot -s tests/verificar_<nome>.gd -- --capturas`. Saída em `/tmp/`.

## Arquitetura

- `core/`: regras puras. Funções estáticas recebem `GameState` e devolvem `Array[String]`. Sem nós, cenas ou autoloads.
- Autoloads: `Settings`, `SaveSystem`, `UiTheme`, `Transicao`, `Game`.
- Cenas leem `Game.state` e reagem a `tempo_mudou` e `evento`.
- Personagem completo: `FiguraPersonagem` + `PaperDoll`. `BonecoDev` e `RetratoDev` só cobrem combinação incompleta.
- `ControladorExpressao` lê `CatalogoPaper` com `load()`, não pelo nome global.
- Save em `user://save.json`. `SCHEMA_VERSION` atual: 13. Campo novo exige `to_dict`, `from_dict` e passo em `migrar`.

## Convenções

- Domínio em português. API do Godot em inglês. Indentação com tab. Tipagem estática.
- Dinheiro em centavos (`int`). Formate na interface com `Finance`.
- JSON de save devolve `float`: use `int()`.
- `:=` não infere `Variant`. Divisão inteira gera aviso: use `>> 1`, `int(x / n.0)` ou `@warning_ignore`.
- Em autoload, `load()`, não `preload()`.
- Cores só pela `Paleta`. Estilo pelo tema (`theme_type_variation`).
- Cena nova: raiz em tela cheia, `Fundo`, `Palco` 844×390 centralizado.
- App do celular: no máximo 548×204. Texto longo em `ScrollContainer`. Botões numa barra fixa.

## Restrições

- Toda animação de enfeite respeita `Settings.reduzir_movimento` e tem pose parada.
- Expressão, piscar, fala e respiração não entram no save.
- Não redesenhe PNG aprovado. Não use `scale` para crescer personagem. Não mova a raiz para simular respiração.
- Não invente diálogo, NPC fixo ou fallback que habilite opção sem arquivo.
- O posto de costas V1 está integrado só para dois presets: homem médio/moletom/cacheado e mulher média/camisa/curto, sem acessórios. Aparência divergente continua no fluxo frontal. Daily, entrevista e o desktop não recebem essa estação no lugar da cena atual.
- Não implemente caminhada, café nem a expansão da pose para os outros conjuntos sem um pacote específico.

## Fluxo

1. Leia `AGENTS.md` e o documento de `docs/` da área.
2. Mude a regra em `core/` com teste em `tests/test_*.gd`.
3. Rode a suíte antes de encerrar.
4. Atualize `docs/`, o roadmap e, se a mudança for visível para quem joga ou para outro agente, `AGENTS.md` e `CLAUDE.md`.
