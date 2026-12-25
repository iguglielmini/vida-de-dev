# Vida de Dev · Videochamada V3
Pacote de correção de layout da Daily e das conversas de expediente. Referência aprovada em 24/12/2026.

## Conteúdo
- `referencia/daily-v3-aprovada.png`: mockup que define a direção visual; não é uma textura para desenhar a tela inteira.
- `docs/PROMPT-CLAUDE.md`: ordem de integração no repositório real.
- `docs/layout.json`: medidas lógicas, áreas, cores e regras de composição.
- `docs/VALIDACAO.md`: o que foi validado e o que ainda é obrigatório verificar.
- `demo/`: projeto Godot 4.8 isolado, com um componente de UI funcional, duas imagens de cenário e cinco ícones reaproveitados da Entrevista V2 e teste estrutural. A demonstração usa fontes de fallback e slots marcados, sem retratos; a imagem aprovada é a referência estética, não a captura do demo.

## Como usar
Extraia fora do repositório ou em `_arquivo_local/pacotes/importados/`, leia o prompt, e use o componente em `demo/ui/videochamada_v3/` como base. Nunca substitua o `project.godot` do jogo pelo projeto de prova. Não importe o demo inteiro nem duplique a arte de Entrevista V2. Conecte o adaptador real de Paper Doll/figura, a fonte VT323 e os sinais do controlador existentes.

Para executar a prova separadamente:
```sh
cd demo
godot --headless --editor --import --quit
godot --headless -s tests/verificar_videochamada_v3.gd
godot
```
O demo não contém lógica de expediente nem modifica save. Não use os placeholders em produção. As chamadas continuam regidas pelo motor existente. A validação visual final precisa de janela real do jogo, com aparência e texto efetivos.
