# Ciclo de vida das cenas

A cena principal é `scenes/abertura/abertura.tscn`. O terminal da abertura e o da saída (`EfeitoDesligar`) digitam o texto e tocam o clique de `SomDigitacao`. A trilha do título toca na abertura e no menu. O expediente toca o ambiente de escritório.

```text
abertura → tela inicial → novo jogo → casa (introdução na quitinete; `mudanca` só rollback)

A tela inicial candidata V2 desenha o terraço com `MenuInicialArte`. Continuar, Novo jogo, Opções e Sair continuam no controlador `tela_inicial.gd`.
                       → continuar → casa
                       → opções
casa → celular, expediente, fim de jogo
expediente → teste não fica aqui; o teste técnico abre a partir da mensagem
```

Padrão visual: raiz em tela cheia, `Fundo` (`ColorRect`) e `Palco` de 844×390 com offsets −422, −195, 422, 195.

`Transicao` troca a cena. O celular é um controle por cima da casa ou de outra cena. O overlay visual fica num `CanvasLayer` acima do mundo e do HUD. O relógio de `Game` continua em `_process` com o celular aberto.

A tela de opções é uma camada por cima da cena atual, no menu e na pausa da casa. O `z_index` dela fica acima do HUD, da pausa e do personagem, cujo `z_index` acompanha o pé.

`Game` instala `ConviteDaily` como `CanvasLayer`. O convite aparece na casa, no celular ou no expediente e usa os sinais do jogo. Não tem relógio próprio.

Pausa do jogo usa a pausa da árvore. `FiguraPersonagem` é `PROCESS_MODE_PAUSABLE`. Ao sair da árvore, a figura para a animação do rosto e a respiração.

`Character Lab` (`scenes/dev/character_lab.tscn`) é ferramenta interna. Não faz parte do fluxo do jogador. O modo Caminhada V3A demonstra o piloto candidato. A casa jogável não usa essa pose.

`Laboratório de Moradias` (`scenes/dev/laboratorio_moradias.tscn`) também é ferramenta interna. A casa jogável usa o mesmo `CompositorMoradia` da quitinete candidata.

Combinação de paper doll incompleta continua no `BonecoDev` ou, na criação, no `RetratoDev`. A casa, o expediente, a entrevista, Empregos e o fim de jogo usam `FiguraPersonagem`, que escolhe o paper doll quando `CatalogoPaper.combinacao_pronta` é verdadeiro.
