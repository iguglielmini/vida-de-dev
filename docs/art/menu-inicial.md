# Menu inicial

A cena jogável é `scenes/menu/tela_inicial.tscn`. A abertura em `scenes/abertura/` continua sendo o terminal que leva a essa tela. Enquanto o terminal digita, `SomDigitacao` toca o clique de tecla. A trilha do título começa na abertura e segue no menu. Continuar, Novo jogo e Sair param a trilha. Sair no menu dispara o mesmo clique no terminal de desligar.

O visual candidato V2 está em `assets/art/menu/inicial_v2/`. O manifesto manda posições, tamanhos, ordem das sete camadas e duração dos quadros. `MenuInicialArte` monta fundo, livros, caneca, dev, corpo do gato, rabo e fumaça. Logo e painel são decoração: não recebem clique. A referência em `referencia/menu_inicial/v2/` não entra no runtime.

A figura do terraço é arte decorativa. Não usa `FiguraPersonagem`, `PaperDoll` nem `PostoTrabalho`. Não lê a aparência do save.

Três relógios independentes: dev 180/120/150/120 ms, rabo 350/220/180/180/300/180/180/220 ms, fumaça 12 quadros de 140 ms. `reduzir_movimento` fixa o quadro 0. A pausa e a saída da árvore param o avanço. Nada disso entra no save.

O controlador continua em `tela_inicial.gd`. Continuar só aparece quando existe save. Sem save, Novo jogo recebe o foco. O resumo usa nome, data e saldo reais. Sair some no celular. Com save, Novo jogo pede um segundo toque. A seleção usa faixa âmbar, seta e texto escuro. A versão do rodapé vem de `project.godot`.

A arte anterior do parallax permanece em `assets/art/abertura/` para rollback. O aceite visual deste candidato ainda não foi registrado.
