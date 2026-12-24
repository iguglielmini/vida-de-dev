---
name: pixel-art-direction
description: Use quando uma tarefa do Vida de Dev integra, importa, posiciona, anima, recolore ou avalia PNG, sprite, paper doll, pet, moradia, mobília, posto de trabalho ou pacote ZIP de arte, ou quando algo "parece errado" visualmente e a tentação é redesenhar.
---

# Direção de pixel art do Vida de Dev

## Princípio

A arte é produzida fora do Godot e aprovada pelo proprietário. O agente integra, compõe, anima por troca de quadro e testa. Não redesenha pixel aprovado, não substitui PNG por forma geométrica ou desenho procedural, não habilita opção sem arquivo.

## Responsabilidades

- Integrar pacote de arte seguindo o pipeline e o manifesto.
- Proteger os aprovados: paper doll (coleção, `cabelos_frontais_v2/`), posto V1/V2A/V2, rollbacks.
- Manter a identidade: pixel art detalhada, anatomia adulta estilizada, Nearest, deslocamento inteiro, sem `scale`.
- Separar quatro estados: produzido, integrado, testado, aprovado.

Não é desta skill: API de `Sprite2D`/`AnimatedSprite2D`/`TextureFilter` (`godot-agent-skills:godot-2d`, `godot-agent-skills:godot-animation`), layout de tela (`game-ui-ux`).

## Quando acionar

- ZIP novo em `_arquivo_local/pacotes/recebidos/`.
- Qualquer `.png`/`.import` em `assets/`.
- Sprite desalinhado, cortado, borrado, grande demais.
- Pedido de pose, roupa, cabelo, pet, móvel ou cenário.

## Regras fixas

- Canvas do personagem 128×256, pés (64, 244), camadas em (0, 0), sem escala. Contrato: `assets/art/personagem/paper/prova.json`.
- Altura move só cabeça, cabelos, barba, bigode e óculos (±14 em pé, ±7 sentado).
- Personagem completo: `FiguraPersonagem` + `PaperDoll`. `BonecoDev`/`RetratoDev` só para combinação sem arquivo. Não apague.
- Longo e cacheado, M e F, saem de `cabelos_frontais_v2/` em toda cena frontal.
- Posto de costas: 10 defaults V1/V2A nos sprites originais; fora deles `PostoV1` resolve V2. Mobília sempre do V1.
- Pets: canvas 128×112, âncora (64, 104). Cão desenhado à esquerda, gato à direita, peixe não espelha. Um `CompositorPet`.
- Não troque a aparência do jogador por um piloto (caminhada V3A/V3B.1, contato V2.1) incompatível.
- Importação: sem compressão destrutiva, sem mipmap, `fix_alpha_border=false`. O padrão do Godot vem ao contrário.
- Cores de interface só pela `Paleta`.

## Fluxo de integração

1. Leia `docs/art/asset-pipeline.md` e o texto do pacote em `docs/art/production/`.
2. ZIP em `recebidos/`; prévias em `referencia/`; PNG do jogo em `assets/`; relatórios em `_arquivo_local/`. Nenhum ZIP na raiz.
3. Antes de copiar, confira se o destino já tem arte aprovada. Sobrescrever aprovado exige autorização explícita.
4. Rode o validador do pacote (`python3 tools/validar_<pacote>.py`) e corrija os `.import`.
5. Aponte caminhos no catálogo existente (`CatalogoPaper`, `CatalogoPets`, `CatalogoMoradiasV1`, `CatalogoCaminhada`). Não crie catálogo paralelo.
6. Capture em janela real e compare com a prévia de `referencia/`. Use `superpowers:verification-before-completion`: sem captura, sem "pronto".
7. Pacote move para `importados/`. Doc da área atualizado com status **candidato** até o proprietário aprovar.

## Quando a arte parece errada

Pare. Mostre a captura e o caminho do arquivo. O redesenho é decisão de produção. Correção aceitável em código: âncora, ordem de camada, filtro, posição inteira, espelhamento. Não aceitável: pintar pixel, gerar contorno, `scale`, `modulate` para "consertar" cor aprovada.

## Validação

```bash
godot --headless --import
python3 tools/validar_paper.py
python3 tools/validar_<pacote>.py
godot -s tests/verificar_<area>.gd -- --capturas
```

## Erros comuns

| Erro | Correção |
|---|---|
| `scale` para aumentar personagem | Asset no tamanho certo ou recusa |
| `ColorRect`/`draw_*` no lugar de sprite faltante | Fallback existente ou opção desabilitada |
| "PNG está no disco, então está pronto" | Integrado ≠ testado ≠ aprovado |
| Filtro Linear em textura | Nearest (padrão do projeto) |
| Sobrescrever rollback | Rollback fica no disco |
