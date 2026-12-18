# Posto de trabalho

O que está na cena hoje:

- Antes da entrada e no trajeto, o ambiente da sala ou da casa.
- No quadro e no desafio, o desktop `ComputadorTrabalho`, com Tralha e Zlack.
- Na daily, justificativa, onboarding e interrupção, o desktop some e a sala mostra os personagens.
- No home office, colega ou chefe pode aparecer como retrato dentro do monitor durante essas conversas, se a combinação for paper doll.
- O desafio pode mostrar um recorte do rosto de quem joga.

A pose padrão desses personagens continua a frontal em pé, com respiração.

## Piloto V1

Arte integrada em `assets/art/personagem/paper/posto_v1/`. O manifesto ainda registra `piloto_artistico_nao_integrado`; o estado no jogo é outro: os arquivos estão importados e o laboratório monta a estação. Isso não é a cobertura dos 72 conjuntos.

Presets com arte:

- Homem, corpo médio, altura média, moletom, cabelo cacheado.
- Mulher, corpo médio, altura média, camisa social. O manifesto chama a roupa de `social`. O catálogo usa `camisa`.

Sem óculos, barba ou outro acessório. `PostoV1.preset_de` só devolve o preset quando sexo, corpo, altura, peça e cabelo coincidem e não há acessório. Aparência diferente permanece no desenho que a cena já usava.

A estação mede 240×256. O personagem mede 128×256 e entra em (52, 0), com os pés em (116, 244). Mobília nas coordenadas do manifesto, escala 1. Ordem: mesa, monitor, caneca, teclado, mouse, personagem, cadeira. O sprite completo e as cinco camadas não são desenhados juntos. Recoloração reusa `PaperDoll.recolorir`. Calçado não tem mapa.

Digitação segue a cadência do manifesto e só mexe nos dedos. Parado e reduzir movimento mostram `base`. A pausa da árvore congela o relógio. O quadro não entra no save.

O Character Lab liga o modo Posto V1 por opção. Os botões Preset M e Preset F mostram o preset de demonstração, com esse rótulo na tela. No expediente, a sala troca o desenho em pé pela estação quando a aparência coincide, a sala está visível e a fase não é trajeto, daily, justificativa, onboarding nem interrupção. Enquanto o posto aparece, o painel da sala passa de 236 para 240 de largura, para caber o canvas sem escala. Quadro e desafio continuam no `ComputadorTrabalho`. A daily e a entrevista não recebem a estação no lugar do rosto.

Capturas do Godot em 2026-12-18, em `/tmp/posto-v1-lab-m.png`, `/tmp/posto-v1-lab-f.png`, `/tmp/posto-v1-lab-f-cor.png` e `/tmp/posto-v1-sala-m.png`, mostram pés na sola, mãos sobre o teclado, cadeira sobre o tronco e monitor visível. A revisão dessas imagens não declara aceite visual formal do piloto, nem autoriza substituir o desktop ou a pose frontal das outras aparências.

A pose frontal de programar continua reprovada. Mobiliário modular além deste piloto, evolução de gabinete e periféricos como objetos de jogo também não estão integrados. O desktop é interface, não um sprite de setup.
