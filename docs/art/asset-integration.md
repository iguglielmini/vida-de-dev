# Integração de um pacote

1. Não apague a coleção atual. O backup anterior à coleção aprovada está em `_arquivo_local/backups/` e não faz parte do jogo.
2. Leia o texto em `docs/art/production/` e o JSON. Se o JSON e o código discordarem, o comportamento integrado no código é o que o jogo faz. Ajuste o código só quando a tarefa pedir a integração. O ZIP fica em `_arquivo_local/pacotes/`, não na raiz.
3. Copie os PNG para o caminho que o manifesto descreve, embaixo de `assets/art/personagem/paper/`.
4. Importe no Godot. PNG novo nasce com compressão e `fix_alpha_border`. O contrato pede modo sem compressão destrutiva, sem mipmap e `fix_alpha_border=false`. Corrija os `.import` e reimporte.
5. Aponte o índice em `CatalogoPaper`. Uma opção só entra na criação quando o arquivo existe.
6. Rode `python3 tools/validar_paper.py` e `godot --headless -s tests/rodar_testes.gd`.
7. Capture com janela. Não declare aprovação visual só porque o teste de pixel passou.
8. Atualize `docs/art/` e o roadmap na mesma tarefa.

Caminho ausente é falta. Não desenhe a peça que faltou.
