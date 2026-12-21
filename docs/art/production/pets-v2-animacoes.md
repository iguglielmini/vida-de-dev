# Contrato de arte — Pets V2 Animado

Status: candidato à aprovação visual. Mantém o catálogo de nove pets do V2 estático e não altera regras de gameplay. Todos os sprites de cena usam PNG RGBA 128×112 e chão em (64,104), filtro Nearest. Quadros de animal terrestre foram desenhados em pranchas de ação por raça e extraídos/normalizados, não são deslocamento da imagem inteira. As variantes com pote são composições dos desenhos com o prop de comida/água; as variantes sem pote preservam a pose para cenário com pote independente. Recursos SpriteFrames referenciam PNGs e durações do manifesto.

| Ação | Espécie | Quadros únicos | Comportamento visual |
|---|---|---:|---|
| Parado | Todas | 1 | PNG V2 original idêntico em bytes |
| Andar | Cães/gatos | 4 | Loop de passos; mover no mapa pelo controlador do jogo |
| Latir | Cães | 2 | Boca fechada/aberta/fechada, one-shot |
| Miar | Gatos | 2 | Boca fechada/aberta/fechada, one-shot |
| Comer | Cães/gatos | 2 | Cabeça baixa e mastigação, loop |
| Beber | Cães/gatos | 2 | Cabeça baixa e lambida, loop |
| Carinho | Cães/gatos | 2 | Expressão feliz e inclinação da cabeça, one-shot |
| Nadar | Peixe | 12 | Peixe se desloca e vira dentro do aquário fixo |
| Comer | Peixe | 8 | Sobe em direção aos grãos e volta |
| Observar | Peixe | 6 | Nado de aproximação na interação, sem tocar fisicamente |

Os pares adicionais `comer_sem_pote` e `beber_sem_pote` são para um mundo com potes independentes. Os PNGs do pote, peixe e aquário vazio também são fornecidos. O peixe nadando usa o novo fundo de aquário sem peixe, visualmente semelhante à imagem estática original. A seleção conserva a arte original.

## Cadências
Andar 145/115/145/115 ms; latir 120/200/180; miar 120/260/180; comer 210/210 e beber 135/135; carinho 220/480/260; peixe nadar 12×140 ms; ações aquáticas de alimentação/observação com cadência variável no manifesto. Não inferir cadência pelo nome de arquivo. SpriteFrames usa 10 FPS de base e duração relativa por quadro.

## Observações
Os cães estão desenhados voltados à esquerda e gatos à direita, espelhar em runtime quando requerido. No peixe, a direção já varia por quadro. Todos os estados terrestres assentam as patas no chão. Pose de locomoção e poses de ação são artes específicas, podem ter pequenas variações de traço por quadro: avaliar visualmente no Godot antes do aceite formal. Carinho é reação do animal, não uma mão ou corpo humano novo; o código do jogo controla a interação e eventual animação do jogador. Latidos/miados nesta entrega são visuais, sem áudio, com indicação de quadro para sincronização de som se já existir.

Nenhuma mecânica nova foi implementada no projeto original. As pranchas/GIFs são prévias compostas dos arquivos finais, não capturas de jogo. O aceite visual depende do usuário.
