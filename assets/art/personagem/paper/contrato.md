# Contrato do paper doll

Canvas **128×256**. Um pixel do arquivo é um pixel lógico. Filtro Nearest. Escala só inteira, na apresentação.

Pés de todas as alturas: **(64, 244)**. A altura move a cabeça, os ombros, o quadril e as mãos. Não estica o sprite.

| Ponto | Médio, corpo médio |
|---|---|
| Cabeça | (64, 52) |
| Olho esquerdo / direito | (52, 48) / (76, 48) |
| Pescoço | (64, 84) |
| Ombro esquerdo / direito | (42, 96) / (86, 96) |
| Quadril (centro) | (64, 148) |
| Mão esquerda / direita | (30, 156) / (98, 156) |
| Pés | (64, 244) |

Ombro a partir do centro: magro 16, médio 22, musculoso 26, gordo 30. No feminino, magro, médio e musculoso ficam 2 px mais para dentro. Baixo desce esses pontos 16 px. Alto sobe 16 px. Os pés não se movem.

`template_medio.png` é a guia. Desenhe por cima e apague a guia. Ela não é personagem.

## Arquivo

PNG RGBA. Alpha só 0 ou 255. Sem JPEG, sem pixel semitransparente, sem redimensionar o canvas. Até 48 cores opacas por arquivo. Pixel sem vizinho opaco é erro. No Godot, o import fica sem mipmap, compressão lossless e com Fix Alpha Border desligado. Cada peça personalizável é um arquivo. Careca, sem barba e sem óculos não têm textura: a camada fica de fora. Um id nunca aponta para o arquivo de outro id.

Ordem, de trás para a frente: cabelo traseiro, corpo, cabeça, calça, calçado, roupa, olhos, sobrancelhas, boca, barba, bigode, cabelo frontal, óculos, acessório.

A cabeça neutra da prova é pele de crânio, orelha e pescoço, com um rosto neutro. Cabelo, barba, bigode, óculos e roupa não entram nela. Olhos, sobrancelhas e bocas trocáveis têm pasta própria e ainda não fazem parte da prova.

## Prova, produzir agora

Um corpo médio e uma cabeça neutra por sexo. Três cabelos (curto, longo, cacheado) e careca, que é ausência. Curto não tem arquivo traseiro. Longo e cacheado têm frente e trás. Camiseta, moletom, social, calça e calçado por sexo, no corpo médio e altura média. Um óculos. Uma barba curta masculina. Sem óculos e sem barba são ausência.

São 26 arquivos, listados em `prova.json`.

## Não produzir ainda

Outros corpos, outras alturas, mais cabelos, olhos, sobrancelhas, bocas, bigodes e os quadros de animação. A prova média precisa estar aceita antes.

Animação prevista, sem quadro nenhum: respirar, falar, andar, sentar. O quadro da prova é um só, `frente_0`, em pé. Com reduzir movimento, o jogo usa esse quadro parado.

## Cena e ferramentas

Character Lab: `scenes/dev/character_lab.tscn`. Mostra cada camada, liga e desliga, troca sexo, corpo, altura, cabelo, roupa, óculos e barba, desenha as âncoras, mostra o tamanho nativo e a escala inteira, compara dois personagens e exporta a composição. Cor de pele, cabelo e roupa fica registrada e não altera o pixel enquanto o PNG não tiver mapa de sombra.

`tools/template_paper.py` gera a guia. `tools/validar_paper.py` confere tamanho, alpha, duplicata e lista o que falta. Não recorta a pintura antiga.

## Migração

A casa, o expediente, a entrevista, o app Empregos e o fim de jogo continuam no `BonecoDev`. A criação continua no `RetratoDev` até os 26 arquivos existirem. Nesse momento a vitrine passa ao `PaperDoll` e só oferece cabelo e peça cujo arquivo existe. A casa ainda precisa ser trocada no mesmo passo, preservando o ponto dos pés. Os dois desenhistas antigos permanecem até essa troca ser vista no jogo.
