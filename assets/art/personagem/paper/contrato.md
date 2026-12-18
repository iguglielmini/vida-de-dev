# Contrato do paper doll — V2

Canvas **128×256**. Um pixel do arquivo é um pixel lógico. Filtro Nearest. Escala só inteira, na apresentação.

A V1 está em `v1/prova.json` e `v1/contrato.md`. Ela afastava os olhos a 24 px, em (52, 48) e (76, 48), e o pescoço ficava em y = 84. Essa medida não cabe na referência `referencia/personagens/vida-de-dev-cabecas-previa.png`. A V2 mede o desenho e move a âncora. O rosto não é esticado.

Pés de todas as alturas: **(64, 244)**. A altura move a cabeça, os olhos, o nariz, a boca, o pescoço, os ombros, o quadril e as mãos. Não estica o sprite.

## Prova masculina, corpo médio, altura média

Cabeça desenhada: x 46–83, y 26–77 (38×52). Pupilas a 15 px.

| Ponto | Coordenada |
|---|---|
| Cabeça | (64, 52) |
| Olho esquerdo / direito | (57, 48) / (72, 48) |
| Nariz | (64, 55) |
| Boca | (64, 60) |
| Pescoço | (64, 77) |
| Ombro esquerdo / direito | (42, 89) / (86, 89) |
| Quadril | (64, 141) |
| Mão esquerda / direita | (30, 149) / (98, 149) |
| Pés | (64, 244) |

## Prova feminina

Cabeça desenhada: x 46–83, y 24–74 (38×51). Pupilas a 14 px. O ombro médio entra 2 px de cada lado.

| Ponto | Coordenada |
|---|---|
| Olho esquerdo / direito | (57, 48) / (71, 48) |
| Nariz | (64, 53) |
| Boca | (64, 58) |
| Pescoço | (64, 74) |
| Ombro esquerdo / direito | (44, 89) / (84, 89) |

Cabeça, quadril, mãos e pés coincidem com o masculino. O óculos feminino é outro arquivo, `acessorios/oculos_f.png`, porque a distância dos olhos não é a mesma. O rosto não é deformado para caber num óculos só.

O pescoço desenhado encosta na âncora. O tronco futuro começa nessa linha: não há faixa transparente entre a cabeça e o corpo. O ombro fica 12 px abaixo do pescoço masculino. O quadril e as mãos subiram os mesmos 7 px que o pescoço masculino, para a perna não encolher diante da cabeça maior. A perna, do quadril ao pé, mede 103 px. O pescoço do desenho não foi alongado.

Ombro a partir do centro: magro 16, médio 22, musculoso 26, gordo 30. No feminino, magro, médio e musculoso ficam 2 px mais para dentro. Baixo desce esses pontos 16 px. Alto sobe 16 px. Os pés não se movem.

`template_medio.png` é a guia masculina. `template_medio_4x.png` é a mesma guia em 4×, Nearest. Desenhe por cima e apague a guia. Ela não é personagem.

## Arquivo

PNG RGBA. Alpha só 0 ou 255. Sem JPEG, sem pixel semitransparente, sem redimensionar o canvas. Até 48 cores opacas por arquivo. Pixel sem vizinho opaco é erro. No Godot, o import fica sem mipmap, compressão lossless e com Fix Alpha Border desligado. Cada peça personalizável é um arquivo. Careca, sem barba e sem óculos não têm textura: a camada fica de fora. Um id nunca aponta para o arquivo de outro id.

Ordem, de trás para a frente: cabelo traseiro, corpo, cabeça, calça, calçado, roupa, olhos, sobrancelhas, boca, barba, bigode, cabelo frontal, óculos, acessório.

A cabeça neutra da prova é crânio, orelha, pescoço e um rosto neutro. Cabelo, barba, bigode, óculos e roupa não entram nela. Olhos, sobrancelhas e bocas trocáveis têm pasta própria, um arquivo por sexo, e ainda não fazem parte da prova.

A máscara irmã `{nome}_mapa.png` recolore pelo canal G: 0 copia o pixel, 64/96/128/144 são sombra e luz. `resultado = cor × (G / 128)`, com teto em 255. Na cabeça, olho, sobrancelha, nariz, boca e contorno ficam em G 0, para continuar visíveis na pele escura. No cabelo, o contorno (pixel opaco com vizinho transparente) também fica em G 0. O miolo do cabelo e a pele usam os outros valores.

## Prova, produzir agora

Um corpo médio e uma cabeça neutra por sexo. Três cabelos (curto, longo, cacheado) e careca, que é ausência. Curto não tem arquivo traseiro. Longo e cacheado têm frente e trás. Camiseta, moletom, social, calça e calçado por sexo, no corpo médio e altura média. Um óculos por sexo, cada um no vão das próprias pupilas. Uma barba curta masculina. Sem óculos e sem barba são ausência.

São 27 arquivos, listados em `prova.json`. O vigésimo sétimo é `acessorios/oculos_f.png`: a distância entre as pupilas mudou e o óculos feminino não deforma o masculino. As duas cabeças e o cabelo curto masculino já estão no canvas. Os corpos, as roupas e os calçados ainda não.

## Não produzir ainda

Outros corpos, outras alturas, mais cabelos, olhos, sobrancelhas, bocas, bigodes e os quadros de animação. A prova média precisa estar aceita antes.

Animação prevista, sem quadro nenhum: respirar, falar, andar, sentar. O quadro da prova é um só, `frente_0`, em pé. Com reduzir movimento, o jogo usa esse quadro parado.

## Cena e ferramentas

Character Lab: `scenes/dev/character_lab.tscn`. Mostra cada camada, liga e desliga, troca sexo, corpo, altura, cabelo, roupa, óculos e barba, desenha as âncoras do sexo, mostra o tamanho nativo e a escala inteira, compara dois personagens e exporta a composição. Cor de pele e de cabelo altera o pixel quando o PNG tem mapa.

`tools/template_paper.py` gera a guia. `tools/validar_paper.py` confere tamanho, alpha, duplicata e lista o que falta. `tools/acabar_cabecas.py` regrava as duas cabeças a partir da referência, sem mudar o tamanho lógico. Não recorta a pintura antiga.

## Proporção do próximo conjunto

A geração de corpos por código está suspensa. Os PNGs instalados continuam valendo até um conjunto externo ser aprovado. O compositor não estica arquivo: tamanho diferente de `prova.json` é recusado. Trocar o canvas no futuro exige o manifesto e todos os PNGs no mesmo tamanho, com os rostos copiados pixel a pixel.

A cabeça medida nos arquivos aprovados, sem cabelo e sem pescoço:

| | Crânio | Queixo | Altura |
|---|---:|---:|---:|
| Homem | y 26 | y 69 | 44 px |
| Mulher | y 24 | y 66 | 43 px |

Do crânio à sola y = 244 dá 5,0 cabeças no homem e 5,1 na mulher. 128×256 já cobre a faixa de 4,5 a 5,5. 128×288 e 160×320 não entram: o extra de altura vira perna, e a largura 160 não aumenta o rosto sem esticá-lo. A vitrine usa a sola do contrato, que segue em (64, 244).

## Coleção aprovada

Os PNGs de `colecao_aprovada/` são a arte em uso na criação, na casa e nas cenas que passam pelo `FiguraPersonagem`. O compositor continua o mesmo. A roupa escolhe o conjunto inteiro de corpo visível, roupa, calça e calçado. Cabeça, cabelo, barba, bigode e óculos ficam independentes. Barba curta e longa já trazem bigode. A camisa xadrez existe só em `presets/` e não entra como peça. Sem cor personalizada, o PNG original é desenhado. A coleção antiga permanece no diretório para comparação. O backup anterior à troca está em `_arquivo_local/backups/backup-paper-antes-colecao.tar`.

## Migração

A criação, a casa, o escritório, o expediente, a entrevista, as reuniões, o app Empregos e o fim de jogo usam o mesmo `FiguraPersonagem`. Combinação completa desenha o `PaperDoll` na pose frontal parada. Combinação incompleta continua no `BonecoDev`. Não há quadro de sentar, andar ou respirar. O colega no monitor e os NPCs sem arquivos completos permanecem no desenho provisório. A criação mostra o `PaperDoll` somente quando a combinação escolhida tem corpo, cabeça, cabelo (se não for careca), roupa, calça e calçado. Óculos ou barba ligados também precisam do arquivo. Opção sem PNG aparece desabilitada e marcada como falta. Combinação incompleta não usa a pintura antiga como se fosse o paper doll: a prévia antiga fica identificada até o conjunto existir. Os pés do paper doll ficam na âncora do contrato.
