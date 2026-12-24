---
name: game-ui-ux
description: Use quando uma tarefa do Vida de Dev cria ou ajusta tela, cena de interface, HUD, app do Celular V4, popup, modal, menu, foco, toque, texto que não cabe, tema, fonte ou cor, ou quando algo fica cortado, sobreposto ou inalcançável no viewport 844×390.
---

# UI e UX do Vida de Dev

## Princípio

Toda tela vive num palco 844×390 em paisagem, legível em celular, operável por toque e por teclado, estilizada pelo tema e pela `Paleta`. Lógica de decisão fica no domínio; a interface só apresenta.

## Responsabilidades

- Layout dentro do palco e das áreas seguras do Celular V4.
- Estilo por `theme_type_variation` em `UiTheme`, cores da `Paleta`, VT323 no texto, Press Start 2P nos títulos, sem antialiasing.
- Entrada: toque emulado, clique, foco por teclado, Esc em camadas.
- Acessibilidade de interface: `Settings.reduzir_movimento`, legenda inteira, contraste da paleta.

Não é desta skill: nós `Control`, containers e sinais de UI em geral (`godot-agent-skills:godot-ui`), entrada (`godot-agent-skills:godot-input`), arte dos ícones (`pixel-art-direction`), texto (`game-narrative`).

## Quando acionar

- Cena nova em `scenes/` ou componente em `ui/`.
- App do celular em `scenes/celular/`.
- HUD da casa ou do expediente, popup, gate de habilidades.
- "Texto cortado", "botão escondido", "não dá para tocar".

## Contratos

- Cena nova: raiz em tela cheia, `Fundo`, `Palco` 844×390 centralizado (offsets −422, −195, 422, 195).
- Celular V4: telefone retrato fixo à direita (624,18,190,354), painel único à esquerda (20,18,584,354). Nada gira para paisagem. Overlay em `CanvasLayer`.
- App do celular: largura útil 536 (`scenes/celular/app_celular.gd`, `TemaCelularV4`); alguns docs ainda dizem 548. Altura 204. Texto longo em `ScrollContainer`; botões numa barra fixa.
- IDs: `vagas` é Linkadão, `empregos` é Contratos. Não renomeie.
- Esc: modal → app → painel → celular.
- Textos de app em `data/` (ex.: `data/linkadao/textos_v1.json`), nunca no script da interface.
- `PopupNotificacao` apresenta; `ValidacaoNovoJogo` decide. Mesmo padrão para toda validação.
- Pausa: interface chama `Game.pausar(motivo, tipo)`/`retomar`, não para o relógio sozinha. `GateHabilidades` em z 405, abaixo da pausa.

## Fluxo

1. Leia o doc de integração da tela em `docs/art/production/` e o ADR (ex.: 0024 HUD).
2. Reaproveite componentes existentes (`ui/celular_v4/cartao_v4.gd`, `ui/popup_notificacao.gd`, `ui/hud_v1/`). Não duplique.
3. Monte no tema; nenhuma cor literal fora da `Paleta`.
4. Teste com entrada real: evento de clique/toque, nunca chamada direta do método. Siga `tests/verificar_celular_v4_interacao.gd` como modelo.
5. Capture em 1× (844×390) e 2× (1688×780). Confira corte, sobreposição e foco visível.
6. Com reduzir movimento ligado, a tela continua utilizável e sem animação de enfeite.
7. Doc da área e `known-issues.md` atualizados; status candidato até aceite.

## Validação

```bash
godot --headless -s tests/verificar_<tela>.gd
godot -s tests/verificar_<tela>.gd -- --escala=1 --capturas
godot -s tests/verificar_<tela>.gd -- --escala=2 --capturas
python3 tools/validar_celular_v4.py
```

## Erros comuns

| Erro | Correção |
|---|---|
| `add_theme_color_override` com cor literal | Variação de tema ou constante da `Paleta` |
| Texto do app hardcoded | JSON em `data/` |
| Testar clique chamando `_on_pressed()` | Evento real de entrada |
| Tela pensada para retrato | Paisagem 844×390 sempre |
| Tween de enfeite sem checar `reduzir_movimento` | Pose parada quando ligado |
| Botão a menos de ~24 px de altura útil | Alvo de toque maior; o dedo não é o mouse |
