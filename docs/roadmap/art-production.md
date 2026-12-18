# Roadmap artístico

## Implementado e validado por teste

A coleção aprovada está integrada: dois sexos, quatro corpos, três alturas, camiseta, moletom e camisa social, quatro cabelos, barba curta e longa, bigode, óculos e recoloração por máscara. São 72 conjuntos. O validador de 2026-12-17 contou 544 sprites no canvas 128×256. O mesmo comando listou caminhos antigos de cabelo como ausentes e saiu 0.

Expressões, piscar, fala e respiração estão integrados e cobertos por `tests/test_expressoes.gd`, `tests/test_animacao_rosto.gd` e `tests/test_respiracao.gd`. A aprovação visual formal de cada piloto não está registrada como concluída no repositório. Capturas do Godot são o passo seguinte de revisão, não um carimbo automático.

## Assets no disco, fora do jogo

- `assets/art/personagem/paper/v1/`.
- `quitinete.png` e `quitinete_noite.png`.
- Ids sem PNG modular: cavanhaque, polo, blazer, cabelos antigos (`baguncado`, `chanel`, `rabo` e outros).
- Olhos, sobrancelhas e bocas listados em `prova.json` como preparados.

## Piloto integrado, aceite visual em aberto

Posto de trabalho V1: dois presets de costas, três quadros de digitação e seis peças de mobília. Validação de arquivo em `tools/validar_posto_v1.py` (66 PNGs). Testes em `tests/test_posto_v1.gd`. Capturas do Godot em `/tmp/posto-v1-*.png`. A revisão dessas capturas conferiu encaixe de pés, mãos, cadeira e monitor. O aceite visual formal do piloto, como decisão de produção, não está registrado. A expansão para os 72 conjuntos não está feita.

## Aguardando arte

- A mesma pose de três quartos de costas para os outros corpos, alturas, roupas, cabelos e acessórios.
- Mobília modular, computadores, monitores e periféricos como objetos.
- Evolução da quitinete e dos escritórios por tipo de empresa.
- Sprites de veículos.
- Objetos interativos além do celular e do desktop de interface.
- Efeitos sonoros e trilha.

## Planejado junto com o software

Pets novos, interface de startup e freela, e os cenários de banco, consultoria e big tech fictícia. Hoje esses lugares existem como texto de vaga.

## Reprovado ou substituído

Pose frontal de programar. Geração geométrica de corpo. Camisa xadrez como peça modular: permanece referência fundida, não um slot.

## Em produção

O pacote aberto é a expansão do posto além dos dois presets. `andar` e `sentar` no manifesto frontal continuam nomes reservados, sem quadro da coleção em pé.
