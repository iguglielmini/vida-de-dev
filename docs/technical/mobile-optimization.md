# Celular e desempenho

O alvo é Android e iOS, só na horizontal. O que já está no projeto:

- Viewport baixa, 844×390, com Nearest.
- Renderer de compatibilidade também no mobile.
- Toque emulado no desktop para exercitar a mesma entrada.
- Paper doll em um `ImageTexture` cacheado, em vez de um nó por camada.
- Animações em deslocamento inteiro de 1 px e troca de PNG, sem shader e sem escala.

O que ainda não está feito:

- Não há preset de exportação.
- Não há orçamento medido de memória dos 544 sprites no aparelho.
- O áudio autorizado está no jogo. Ainda não há mixagem medida de trilha e ambiente para alto-falante de celular.
- O Character Lab e os testes de captura rodam no desktop.

Otimização mobile entra no roadmap. Não marque o jogo como publicado em loja.
