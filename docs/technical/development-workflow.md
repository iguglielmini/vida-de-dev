# Fluxo de desenvolvimento

## Máquina

Godot 4.8 estável. No macOS com Homebrew, o binário `godot` no PATH é o esperado pelos comandos. No Windows, instale o Godot 4.8 padrão e deixe `godot` no PATH, ou chame o executável pelo caminho completo. Python 3 serve para `tools/`.

Abra a pasta no editor ou rode:

```bash
godot --path . 
godot --headless --import
godot --headless -s tests/rodar_testes.gd
```

O primeiro import depois de PNG ou WAV novo é obrigatório. Ajuste `.import` de personagem conforme [../art/asset-integration.md](../art/asset-integration.md). Os WAV de `assets/audio/` ficam em PCM, `compress/mode=0`.

## Mudança de regra

1. Função estática em `core/`, recebendo `GameState` e devolvendo eventos.
2. Teste em `tests/test_*.gd`.
3. Se o save ganha campo, suba `SCHEMA_VERSION` e escreva `migrar`.
4. A cena só reage ao estado e aos sinais.
5. Atualize `docs/` na mesma tarefa. Se a regra muda o que outro agente precisa saber, atualize `AGENTS.md`. `CLAUDE.md` só muda quando a regra operacional muda.

## O que esta tarefa não autoriza

Não altere pixel aprovado para "corrigir" um teste. Não habilite opção sem arquivo. Não marque pose futura como integrada.

## Contribuição

Não há remote obrigatório neste documento. Commits só quando pedidos. Mensagens curtas, em português, no estilo já usado no histórico (`feat:`, `fix:`, `chore:`). Não commite `.godot/`, save local nem ZIP de arte como se fosse código, a menos que o dono do projeto peça para versionar o pacote.
