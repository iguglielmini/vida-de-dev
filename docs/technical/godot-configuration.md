# Configuração do Godot

`project.godot`:

- Nome Vida de Dev, versão `0.1.0`.
- Godot 4.8, feature `GL Compatibility`.
- Cena inicial `res://scenes/abertura/abertura.tscn`.
- Viewport 844×390. Janela de desenvolvimento 1688×780.
- Stretch `canvas_items` com aspecto `expand`.
- Orientação handheld 4, paisagem com sensor.
- Toque emulado a partir do mouse.
- Filtro de textura padrão 0, Nearest.
- Renderer `gl_compatibility` no desktop e no mobile.
- Sem C#. Sem preset de exportação no repositório.

Fontes em `assets/fonts/`: VT323 e Press Start 2P, carregadas com `load()` em `UiTheme`. Licença OFL.

Não há `export_presets.cfg`. Publicar para Android ou iOS ainda exige criar o preset no editor.
