# Roadmap artístico

## Implementado e validado por teste

A coleção aprovada está integrada: dois sexos, quatro corpos, três alturas, camiseta, moletom e camisa social, quatro cabelos, barba curta e longa, bigode, óculos e recoloração por máscara. São 72 conjuntos. O validador de 2026-12-17 contou 544 sprites no canvas 128×256. O mesmo comando listou caminhos antigos de cabelo como ausentes e saiu 0.

Expressões, piscar, fala e respiração estão integrados e cobertos por `tests/test_expressoes.gd`, `tests/test_animacao_rosto.gd` e `tests/test_respiracao.gd`. A aprovação visual formal de cada piloto não está registrada como concluída no repositório. Capturas do Godot são o passo seguinte de revisão, não um carimbo automático.

## Assets no disco, fora do jogo

- `assets/art/personagem/paper/v1/`.
- `quitinete.png` e `quitinete_noite.png`.
- Ids sem PNG modular: cavanhaque, polo, blazer, cabelos antigos (`baguncado`, `chanel`, `rabo` e outros).
- Olhos, sobrancelhas e bocas listados em `prova.json` como preparados.

## Aguardando arte

- Personagem sentado, de três quartos de costas, com monitor e código. Direção aprovada. Sem sprite.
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

Não há um pacote aberto nesta auditoria. `andar` e `sentar` no manifesto são nomes reservados, sem quadro.
