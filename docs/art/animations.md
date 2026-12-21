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

## Posto de costas

Integrado fora do save. V1 tem dois presets. V2A acrescenta oito. V2 cobre as 72 geometrias quando a aparência tem arte. Cada pose tem três quadros: `base`, `digitar_esq`, `digitar_dir`. A cadência é base 180 ms, esquerda 120 ms, base 150 ms, direita 120 ms, e só corre enquanto a estação está digitando. Parado e `reduzir_movimento` mostram `base`. A pausa congela o relógio visual. A pose de costas não pisca, não fala e não respira com os quadros frontais. O relógio e o compositor são os mesmos para as três coleções. A respiração frontal continua valendo para longo e cacheado novos: as duas camadas sobem com a cabeça.

## O que não está integrado

`prova.json` lista `andar` e `sentar` entre as animações previstas. Não há café no personagem jogável. A caminhada candidata tem quatro quadros por direção. A fase segue a distância percorrida. Parado volta ao Paper Doll frontal, com piscar e respiração. Reduzir movimento congela o quadro 0. A casa jogável anda só nas aparências com preset. A digitação de costas vale para as aparências que `PostoV1.preset_de` reconhece. A estação residencial V1.2 ainda não tem pose de sentar ou programar; o Posto V2 aprovado permanece no expediente.

O menu inicial candidato anima só a arte decorativa do terraço: mãos do dev, rabo do gato e fumaça do café. Esses loops não entram no save e param com reduzir movimento.

## Pets

Candidato. `CompositorPet` monta um `AnimatedSprite2D` por pet, com `SpriteFrames` em cache. Canvas 128×112, âncora (64, 104), filtro Nearest. Andar é ciclo no sprite; o deslocamento vem de `Moradores`. A posição lógica do pet permanece em ponto flutuante. Só o sprite arredonda. Cães nascem desenhados à esquerda e gatos à direita. O espelho não desloca o retângulo. Peixe não espelha. `parado` usa o PNG V2. Sem pet não há compositor. Reduzir movimento congela um quadro significativo da ação e impede o passeio. A pausa congela o avanço. Sair da cena encerra o compositor. No Novo Jogo V2, a prévia usa o mesmo `CompositorPet`. Com reduzir movimento, volta ao sprite estático.

Os oito pets terrestres têm `dormir`: dois quadros alternados a 1050 ms. Cães e gatos passeiam na faixa da casa. O peixe nada no aquário. A casa dispara carinho ou observar quando o cuidado existente do app Saúde termina. Comer e beber autônomos esperam regra de estoque. O pet não tem som próprio. O clique de digitação vale só para os terminais da abertura e da saída. Cuidados novos, potes, cama, brinquedo e balão de pensamento não estão implementados. O piloto de contato V2.1B entra no palco só para `m_musculoso_alto_moletom` com Pug, Laranja ou peixe. A cabeça reutiliza o Paper Doll aprovado e compensa o deslocamento de altura. O aquário usa o mesmo `CompositorPet`. Fora dessa combinação, a figura frontal permanece. Qualquer pose nova do dev usa o Paper Doll aprovado, via `FiguraPersonagem`. O ADR 0011 permanece PROPOSTO. A prioridade atual é visual.

O popup de validação do Novo Jogo abre e fecha com fade curto. `reduzir_movimento` mostra a pose parada, sem fade. Nada disso entra no save. O aceite visual ainda não está registrado.

No palco do Novo Jogo, a fumaça da caneca, o brilho da estrela e a respiração do personagem respeitam `reduzir_movimento`. A fumaça nasce em `origem_fumaca_cafe` e não acompanha a figura. O pet permanece com as patas em `chao_palco` durante a animação. A composição do palco é candidata e ainda não tem aceite visual.

A pose de programar de frente foi reprovada. A direção de três quartos de costas está aprovada para as 72 geometrias. O proprietário aprovou o V2 e os cabelos frontais em 2026-12-19. `baguncado`, `cavanhaque` e barba feminina continuam em pé na sala.

## Pausa, redução de movimento e cache

Reduzir movimento mostra a cabeça da expressão atual e o corpo base. Os relógios podem continuar, para as fases não sincronizarem quando a opção desliga. A pausa da árvore para o `_process`. Sair da árvore limpa os timers da figura.

O cache do `PaperDoll` reaproveita PNG e máscara. A chave inclui caminho, cor e deslocamento, então inspirar e outra cor não colidem com a montagem base.
