# Acessibilidade

`Settings.reduzir_movimento` desliga animação de enfeite. O estado fica em `user://config.cfg`. Atribuir o campo direto não grava. Os setters chamam `salvar()`.

Com a opção ligada:

- A figura mostra a cabeça da expressão atual e o corpo base. Piscar, fala e respiração não aparecem.
- A legenda da entrevista aparece inteira.
- O pet fica parado. O peixe já fica parado.
- O menu inicial mostra o quadro 0 do dev, do rabo e da fumaça e suspende os três relógios.
- Relógios internos podem continuar contando, para as fases não alinharem quando a opção desliga. A imagem mostrada é a parada.
- A abertura e a saída mostram o terminal inteiro, sem digitação e sem clique de tecla.

A pausa do jogo usa `PROCESS_MODE_PAUSABLE` na figura. Sair da árvore destrói os timers da animação.

O tema usa VT323 no texto e Press Start 2P nos títulos, sem antialiasing. Não há modo de daltonismo, texto escalável nem audiodescrição. O volume de música controla a trilha e o ambiente. O volume de efeitos controla clique, digitação, erro, vibração e bug. Com reduzir movimento, a digitação não clica.
