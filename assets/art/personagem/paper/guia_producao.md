# Guia de produção — Paper Doll V2

Este documento acompanha o contrato em `prova.json` (versão 2, 27 arquivos). A versão 1 está em `v1/`. O compositor cola cada PNG em (0, 0) de um canvas de 128×256. Não há offset por arquivo.

`template_medio.png` é a guia masculina em tamanho real. `template_feminino.png` é a guia feminina, com a cabeça, o tronco, os olhos, o nariz, a boca, o pescoço e os ombros médios femininos. Os arquivos `*_4x.png` são as mesmas guias ampliadas 4× com Nearest. O arquivo entregue continua 128×256. Desenhe na guia e apague a guia antes de salvar.

## Próxima entrega

Estes nove arquivos fecham os dois primeiros personagens, no corpo médio e na altura média. O cabelo curto masculino já está no kit.

| Arquivo |
|---|
| `corpos/m_medio_medio.png` |
| `corpos/f_medio_medio.png` |
| `cabelos/frente/f_curto.png` |
| `roupas/camiseta_m_medio_medio.png` |
| `roupas/camiseta_f_medio_medio.png` |
| `calcas/m_medio_medio.png` |
| `calcas/f_medio_medio.png` |
| `calcados/m_medio_medio.png` |
| `calcados/f_medio_medio.png` |

A base corporal é anatomicamente neutra, sem detalhe íntimo. Se a leitura pedir, use uma vestimenta interna básica. O tronco começa na linha do pescoço daquele sexo, sem faixa transparente entre a cabeça e o corpo.

## Direção dos corpos

O corpo segue a mesma pintura das cabeças aprovadas, sem esticar o rosto. A cabeça que entra na proporção é só do topo do crânio ao contorno de baixo do queixo. O cabelo curto começa acima disso, e o pescoço desenhado na cabeça fica abaixo. Nessa medida o homem tem 44 px e a mulher 43 px. Com a sola em y = 244, o homem fecha 5,0 cabeças e a mulher 5,1. Os dois cabem em 128×256. Não alongue a canela para chegar nesse número: o espaço que sobra é o pé.

Ombro na primeira linha depois do pescoço já desenhado: homem y = 78, mulher y = 75. Tronco, daí até o períneo, cerca de 1,55 cabeça. Coxa e canela, cerca de 1,0 cabeça cada. O calçado ocupa o que falta até y = 244. Ombro a ombro fica perto de duas larguras de crânio, cerca de 76 px, e cabe no canvas de 128. Não use 128×288 nem 160×320: o primeiro só alonga a figura, e o segundo deixa a cabeça de 38 px pequena no quadro ou pede um rosto esticado.

Não construa o corpo com retângulos, círculos ou boneco geométrico. Não use a pintura antiga do jogo como referência de composição. A cabeça já entregue é a referência.

A referência visual das cabeças é `referencia/personagens/vida-de-dev-cabecas-previa.png`. O rosto não se estica para caber numa âncora antiga.

## Canvas

| | |
|---|---|
| Largura × altura | 128 × 256 |
| Pixel lógico | 1 pixel do arquivo |
| Filtro | Nearest |
| Escala de apresentação | só inteira |
| Formato | PNG RGBA |
| Alpha | só 0 ou 255 |
| Cores opacas | no máximo 48 por arquivo |
| Pixel isolado | não pode |
| Sola | a última linha opaca do corpo e do calçado é y = 244 |

Pés de qualquer altura: (64, 244).

## Cabeças já medidas

| | Masculino | Feminino |
|---|---|---|
| Caixa inclusiva | x 46–83, y 26–77 | x 46–83, y 24–74 |
| Medida | 38 × 52 | 38 × 51 |
| Pupilas | (57, 48) e (72, 48), 15 px | (57, 48) e (71, 48), 14 px |
| Nariz | (64, 55) | (64, 53) |
| Boca | (64, 60) | (64, 58) |
| Base do pescoço | (64, 77) | (64, 74) |

O tronco futuro começa na base do pescoço daquele sexo. Não deixe uma faixa vazia entre o pescoço e o corpo, e não alongue o pescoço desenhado para chegar numa âncora velha.

## Âncoras da prova média

Masculino, ombro a 22 px do centro.

| Ponto | x | y |
|---|---:|---:|
| Cabeça | 64 | 52 |
| Olho esquerdo | 57 | 48 |
| Olho direito | 72 | 48 |
| Nariz | 64 | 55 |
| Boca | 64 | 60 |
| Pescoço | 64 | 77 |
| Ombro esquerdo | 42 | 89 |
| Ombro direito | 86 | 89 |
| Quadril | 64 | 141 |
| Mão esquerda | 30 | 149 |
| Mão direita | 98 | 149 |
| Pés | 64 | 244 |

Feminino, ombro a 20 px do centro. Olho direito, nariz, boca e pescoço mudam. Quadril, mãos e pés não.

| Ponto | x | y |
|---|---:|---:|
| Olho esquerdo | 57 | 48 |
| Olho direito | 71 | 48 |
| Nariz | 64 | 53 |
| Boca | 64 | 58 |
| Pescoço | 64 | 74 |
| Ombro esquerdo | 44 | 89 |
| Ombro direito | 84 | 89 |

## Medidas da prova

Retângulos inclusivos.

| Parte | Retângulo | Medida |
|---|---|---|
| Cabeça masculina | x 46–83, y 26–77 | 38 × 52 |
| Cabeça feminina | x 46–83, y 24–74 | 38 × 51 |
| Tronco masculino | x 36–92, y 77–141 | 57 × 65 |
| Tronco feminino | x 38–90, y 74–141 | 53 × 68 |
| Pernas | x 48–80, y 141–244 | 33 × 104 |
| Ombros masculinos | x 42 até x 86 | 44 px |
| Ombros femininos | x 44 até x 84 | 40 px |
| Perna | quadril (64, 141) → pé (64, 244) | 103 px |

Braço masculino: ombro (42, 89) → mão (30, 149). Braço feminino: ombro (44, 89) → mão (30, 149). A mão não acompanha o ombro, então o braço feminino fica 2 px mais diagonal.

## Área de cada camada

| Camada | Onde pintar |
|---|---|
| Cabelo traseiro | Atrás da cabeça. Longo e cacheado descem pelo corpo. Não cobre o rosto. x 8–119, y 0–200 |
| Cabelo frontal curto | Topo e franja, até a linha dos olhos. O arquivo `m_curto.png` já encaixa na testa nova. x 40–88, y 0–52 |
| Cabelo frontal longo ou cacheado | Topo, laterais e mechas, sem tapar os dois olhos. x 24–104, y 0–168 |
| Corpo | Pele de tronco, braço e perna, a partir da base do pescoço. Sem rosto. |
| Cabeça | Crânio, orelha, pescoço e rosto neutro. Sem cabelo, barba, óculos ou roupa. |
| Calça | Da cintura até acima do sapato. x 46–82, y 133–228 |
| Calçado | Sola em y 244. x 44–84, y 220–244 |
| Roupa | Do pescoço até a barra. x 28–100, y 77–153 |
| Barba | Só a masculina, no queixo, abaixo da boca e acima do pescoço. x 52–76, y 58–76 |
| Óculos masculino | Aro e ponte em volta de (57, 48) e (72, 48). `acessorios/oculos.png` |
| Óculos feminino | Arquivo próprio, em volta de (57, 48) e (71, 48). `acessorios/oculos_f.png`. Não deforme o rosto para reaproveitar o masculino. |

Cabelo curto não tem arquivo traseiro. Careca, sem barba e sem óculos não têm arquivo.

## Máscara

Arquivo irmão `nome_mapa.png`. Alpha igual ao do PNG. R e B em 0. G 0 copia o pixel. G 64, 96, 128 e 144 são sombra forte, sombra, cor escolhida e luz. O cálculo é cor vezes G/128, com teto em 255.

Na cabeça, olho, sobrancelha, nariz, boca e contorno ficam em G 0. Na pele `#5a3a24` esses traços continuam os pixels pintados, e o pescoço recolore. No cabelo, o contorno (pixel opaco encostado no transparente) fica em G 0 e não acompanha a cor escolhida. O miolo do cabelo recolore.

## Fora desta prova

Olhos, sobrancelhas e bocas trocáveis são um arquivo por sexo: `rostos/olhos/m_neutro.png`, `rostos/olhos/f_neutro.png`, e o mesmo para sobrancelhas e bocas. Bigode: `bigodes/m_curto.png`. O rosto neutro desta prova já está pintado na cabeça.

## Âncoras de corpo e altura

Pés sempre em (64, 244). Ombro a partir do centro: magro 16, médio 22, musculoso 26, gordo 30. No feminino, magro, médio e musculoso perdem 2 px de cada lado. Baixo soma 16 em y. Alto subtrai 16. A conta é a de `ContratoPersonagem.ancoras`. Olho, nariz, boca e pescoço usam a tabela `por_sexo` antes do deslocamento.

| Sexo | Corpo | Altura | Cabeça | Olho E | Olho D | Pescoço | Ombro E | Ombro D | Quadril | Mão E | Mão D | Pés |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| m | magro | baixo | (64, 68) | (57, 64) | (72, 64) | (64, 93) | (48, 105) | (80, 105) | (64, 157) | (30, 165) | (98, 165) | (64, 244) |
| m | magro | medio | (64, 52) | (57, 48) | (72, 48) | (64, 77) | (48, 89) | (80, 89) | (64, 141) | (30, 149) | (98, 149) | (64, 244) |
| m | magro | alto | (64, 36) | (57, 32) | (72, 32) | (64, 61) | (48, 73) | (80, 73) | (64, 125) | (30, 133) | (98, 133) | (64, 244) |
| m | medio | baixo | (64, 68) | (57, 64) | (72, 64) | (64, 93) | (42, 105) | (86, 105) | (64, 157) | (30, 165) | (98, 165) | (64, 244) |
| m | medio | medio | (64, 52) | (57, 48) | (72, 48) | (64, 77) | (42, 89) | (86, 89) | (64, 141) | (30, 149) | (98, 149) | (64, 244) |
| m | medio | alto | (64, 36) | (57, 32) | (72, 32) | (64, 61) | (42, 73) | (86, 73) | (64, 125) | (30, 133) | (98, 133) | (64, 244) |
| m | musculoso | baixo | (64, 68) | (57, 64) | (72, 64) | (64, 93) | (38, 105) | (90, 105) | (64, 157) | (30, 165) | (98, 165) | (64, 244) |
| m | musculoso | medio | (64, 52) | (57, 48) | (72, 48) | (64, 77) | (38, 89) | (90, 89) | (64, 141) | (30, 149) | (98, 149) | (64, 244) |
| m | musculoso | alto | (64, 36) | (57, 32) | (72, 32) | (64, 61) | (38, 73) | (90, 73) | (64, 125) | (30, 133) | (98, 133) | (64, 244) |
| m | gordo | baixo | (64, 68) | (57, 64) | (72, 64) | (64, 93) | (34, 105) | (94, 105) | (64, 157) | (30, 165) | (98, 165) | (64, 244) |
| m | gordo | medio | (64, 52) | (57, 48) | (72, 48) | (64, 77) | (34, 89) | (94, 89) | (64, 141) | (30, 149) | (98, 149) | (64, 244) |
| m | gordo | alto | (64, 36) | (57, 32) | (72, 32) | (64, 61) | (34, 73) | (94, 73) | (64, 125) | (30, 133) | (98, 133) | (64, 244) |
| f | magro | baixo | (64, 68) | (57, 64) | (71, 64) | (64, 90) | (50, 105) | (78, 105) | (64, 157) | (30, 165) | (98, 165) | (64, 244) |
| f | magro | medio | (64, 52) | (57, 48) | (71, 48) | (64, 74) | (50, 89) | (78, 89) | (64, 141) | (30, 149) | (98, 149) | (64, 244) |
| f | magro | alto | (64, 36) | (57, 32) | (71, 32) | (64, 58) | (50, 73) | (78, 73) | (64, 125) | (30, 133) | (98, 133) | (64, 244) |
| f | medio | baixo | (64, 68) | (57, 64) | (71, 64) | (64, 90) | (44, 105) | (84, 105) | (64, 157) | (30, 165) | (98, 165) | (64, 244) |
| f | medio | medio | (64, 52) | (57, 48) | (71, 48) | (64, 74) | (44, 89) | (84, 89) | (64, 141) | (30, 149) | (98, 149) | (64, 244) |
| f | medio | alto | (64, 36) | (57, 32) | (71, 32) | (64, 58) | (44, 73) | (84, 73) | (64, 125) | (30, 133) | (98, 133) | (64, 244) |
| f | musculoso | baixo | (64, 68) | (57, 64) | (71, 64) | (64, 90) | (40, 105) | (88, 105) | (64, 157) | (30, 165) | (98, 165) | (64, 244) |
| f | musculoso | medio | (64, 52) | (57, 48) | (71, 48) | (64, 74) | (40, 89) | (88, 89) | (64, 141) | (30, 149) | (98, 149) | (64, 244) |
| f | musculoso | alto | (64, 36) | (57, 32) | (71, 32) | (64, 58) | (40, 73) | (88, 73) | (64, 125) | (30, 133) | (98, 133) | (64, 244) |
| f | gordo | baixo | (64, 68) | (57, 64) | (71, 64) | (64, 90) | (34, 105) | (94, 105) | (64, 157) | (30, 165) | (98, 165) | (64, 244) |
| f | gordo | medio | (64, 52) | (57, 48) | (71, 48) | (64, 74) | (34, 89) | (94, 89) | (64, 141) | (30, 149) | (98, 149) | (64, 244) |
| f | gordo | alto | (64, 36) | (57, 32) | (71, 32) | (64, 58) | (34, 73) | (94, 73) | (64, 125) | (30, 133) | (98, 133) | (64, 244) |

