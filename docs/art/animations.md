# Animações

Há três relógios em `ControladorExpressao`: emoção, quadro do rosto e respiração. `FiguraPersonagem` avança os três e só remonta quando algo visível muda. Trocar o corpo não reinicia o piscar. Parar a boca não para a respiração.

O controlador lê intervalo, sequência de piscar, sequência de fala e sequência de respiração em `CatalogoPaper`. A leitura passa por `load("res://core/catalogo_paper.gd")`, porque o nome global pode sumir no reload do editor. Se o método ainda não estiver disponível, o piscar usa 2500–5500 ms e a respiração fica no quadro base. Isso não grava nada no save.

## Rosto

Integrado. 72 cabeças de animação e 72 máscaras: 2 sexos × 9 expressões × 4 quadros (`piscar_meio`, `piscar_fechado`, `fala_a`, `fala_o`).

Piscar: cabeça atual, meio por 55 ms, fechado por 95 ms, meio por 55 ms, cabeça atual. O intervalo aleatório fica entre 2,5 s e 5,5 s e é único por figura.

Fala: `fala_a`, `fala_o` e a cabeça da expressão, nas durações do manifesto (110, 90, 65, 100 e 75 ms), em loop enquanto a vez durar. Um fator entre 0,88 e 1,12 evita que dois personagens falem no mesmo compasso. Não é lip sync.

Se o piscar acontece durante a fala, o piscar vence e a fala retoma o quadro interrompido. Trocar a expressão no meio resolve o quadro equivalente da expressão nova. Ao encerrar a fala, a boca volta à expressão atual, não a uma expressão que o timer lembrou.

## Respiração

Integrada para os 72 conjuntos. O quadro `inspirar` troca só corpo e roupa. Calça e calçado ficam. A sequência do manifesto é base 1400 ms, inspirar 1000 ms, base 1400 ms, e repete. Cada figura tem fase e um fator entre 0,92 e 1,08.

No inspirar, a cabeça e os acessórios da cabeça sobem 1 px além do deslocamento de altura. Alto fica em −15, médio em −1, baixo em +13. A base soma 0. A raiz do nó não se move. Não há `scale`.

## Posto V1

Integrado como piloto, fora do save. Dois presets, três quadros cada: `base`, `digitar_esq`, `digitar_dir`. A cadência é base 180 ms, esquerda 120 ms, base 150 ms, direita 120 ms, e só corre enquanto a estação está digitando. Parado e `reduzir_movimento` mostram `base`. A pausa congela o relógio visual. A pose de costas não pisca, não fala e não respira com os quadros frontais.

## O que não está integrado

`prova.json` lista `andar` e `sentar` entre as animações previstas. Não há quadros desses movimentos para a coleção. Não há café nem caminhada. A digitação do piloto não vale para os outros corpos.

A pose de programar de frente foi reprovada. A direção de três quartos de costas tem sprite só nos dois presets do posto V1. As outras aparências continuam em pé na sala.

## Pausa, redução de movimento e cache

Reduzir movimento mostra a cabeça da expressão atual e o corpo base. Os relógios podem continuar, para as fases não sincronizarem quando a opção desliga. A pausa da árvore para o `_process`. Sair da árvore limpa os timers da figura.

O cache do `PaperDoll` reaproveita PNG e máscara. A chave inclui caminho, cor e deslocamento, então inspirar e outra cor não colidem com a montagem base.
