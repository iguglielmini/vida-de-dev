---
name: mobile-optimization
description: Use quando uma tarefa do Vida de Dev envolve desempenho, memória, FPS, carregamento, tamanho de textura, áudio em celular, toque, área segura (notch), orientação, resolução de aparelho ou compatibilidade Android e iOS.
---

# Otimização mobile do Vida de Dev

## Princípio

O alvo é Android e iOS em paisagem com o renderer de compatibilidade. Meça antes de otimizar e otimize sem mexer na arte aprovada, no renderer nem na engine.

## Responsabilidades

- Manter o jogo leve no `gl_compatibility`: troca de PNG e deslocamento inteiro, sem shader de enfeite.
- Medir memória, FPS e tempo de carregamento antes e depois.
- Garantir paisagem, toque e área segura em aparelhos com recorte.
- Registrar o que foi medido e o que continua não medido.

Não é desta skill: técnica genérica de profiling (`godot-agent-skills:godot-performance`), configuração de export e lojas (`game-release`, `godot-agent-skills:godot-export-platforms`).

## Quando acionar

- "Está travando", "demora para abrir", "consome memória".
- Asset novo grande (folha de animação, cenário) ou muitos `AnimatedSprite2D`.
- Ajuste de toque, notch, proporção de tela, orientação.

## Configuração que não muda sem aprovação

Lida de `project.godot`:

- Renderer `gl_compatibility` no desktop e no mobile. Não migre para Mobile/Forward+.
- Viewport 844×390, stretch `canvas_items`, aspecto `expand`. Telas mais largas mostram mais fundo; o `Palco` fica centralizado.
- `window/handheld/orientation=4` (paisagem com sensor). Nada em retrato.
- Filtro Nearest padrão. `pointing/emulate_touch_from_mouse=true`.
- Sem addon novo, sem troca de versão do Godot 4.8.

## Pontos conhecidos

- Paper doll compõe num `ImageTexture` cacheado, em vez de um nó por camada. Preserve.
- `CompositorPet` usa cache de `SpriteFrames`. Não crie um por quadro.
- Área segura só é tratada em `scenes/menu/tela_inicial.gd`. Outras telas ainda não; registre antes de generalizar.
- Não há orçamento medido de memória dos sprites no aparelho nem mixagem de áudio para alto-falante de celular (`docs/technical/mobile-optimization.md`).
- Reduzir movimento também reduz trabalho por quadro; não é desculpa para tirar a pose parada.

## Fluxo

1. Reproduza e meça: `get_performance_monitors` (via Beckett) ou `Performance.get_monitor` em janela 844×390. Anote FPS, memória estática, objetos, draw calls.
2. Ache a causa com evidência (`superpowers:systematic-debugging`). Sem medição, sem otimização.
3. Corrija no ponto de custo: cache, pooling, carregamento sob demanda (`ResourceLoader.load_threaded_request`), menos nós, `PROCESS_MODE` correto, processamento parado fora da árvore.
4. Nunca reduza a resolução nem recomprima PNG aprovado por conta própria. Ajuste de `.import` segue `pixel-art-direction` (sem compressão destrutiva, sem mipmap).
5. Meça de novo e compare números.
6. Atualize `docs/technical/mobile-optimization.md` com o que mudou, o número antes/depois e o que continua não medido.

## Validação

- Medição antes e depois registrada.
- Suíte e verificadores da área com 0 falhas (`game-qa`).
- Captura em 844×390 e em uma proporção larga (ex.: 2400×1080 via `--resolution`) sem corte do `Palco`.
- Sem aparelho real: diga isso. Desktop não prova desempenho mobile.

## Erros comuns

| Erro | Correção |
|---|---|
| Trocar renderer "para ganhar FPS" | Exige aprovação |
| VRAM compression em pixel art | Lossless; sem mipmap |
| `scale` para caber em tela maior | O stretch já resolve |
| Declarar "roda bem no Android" sem aparelho | Registrar como não medido |
| Shader de enfeite | Troca de PNG |
