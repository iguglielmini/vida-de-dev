# Acessibilidade

`Settings.reduzir_movimento` desliga animação de enfeite. O estado fica em `user://config.cfg`. Atribuir o campo direto não grava. Os setters chamam `salvar()`.

Com a opção ligada:

- A figura mostra a cabeça da expressão atual e o corpo base. Piscar, fala e respiração não aparecem.
- A legenda da entrevista aparece inteira.
- O pet fica parado. O peixe já fica parado.
- O menu inicial mostra o quadro 0 do dev, do rabo e da fumaça e suspende os três relógios.
- Relógios internos podem continuar contando, para as fases não alinharem quando a opção desliga. A imagem mostrada é a parada.

A pausa do jogo usa `PROCESS_MODE_PAUSABLE` na figura. Sair da árvore destrói os timers da animação.

O tema usa VT323 no texto e Press Start 2P nos títulos, sem antialiasing. Não há modo de daltonismo, texto escalável nem audiodescrição. Volumes de música e efeitos existem nos barramentos, sem arquivos de som.
