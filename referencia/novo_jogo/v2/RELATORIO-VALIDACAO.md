# Validação do lote candidato

Data: 19/12/2026. Validação restrita ao pacote e laboratório isolado, sem acesso à árvore do jogo.

| Comando / verificação | Resultado |
|---|---|
| python3 tools/validar_novo_jogo_v2.py | 903 verificações OK; 152 PNGs de produção; 43 dependências PNG do lab; 8 GIFs |
| godot --headless --path /tmp/vida_de_dev_novo_jogo_lab_v2 --import | saída 0 |
| godot --headless --path /tmp/vida_de_dev_novo_jogo_lab_v2 -s verificar.gd | 486 verificações, 0 falhas (Godot 4.8.stable.official) |
| godot --headless --path /tmp/vida_de_dev_novo_jogo_lab_v2 --quit-after 15 | saída 0 |
| Suíte do projeto real | não executada |

Os checks do laboratório cobrem importação de texturas, dimensões, três SpriteFrames com quadros/duração/loop, as nove escolhas e Sem pet para dois sexos, mudança de quadro, conclusão, repetição, reduzir movimento, pausa e ID inválido. Os checks Python abrangem manifesto/hash, dimensão, PNG não vazio, margens de ninepatch, âncora, limites de máscara, temporização, dependências e GIFs animados.

A prancha e os GIFs são composições offline, não capturas do Godot. A pose de carinho nos gatos, particularmente em algumas combinações femininas, precisa de inspeção do contato mão/cabeça; o aquário precisa de inspeção da sobreposição da palma em janela. As máscaras heurísticas não comprovam recoloração final. Não houve vídeo/captura do runtime gráfico. Nenhum aceite visual das poses está implícito. Não existe cobertura total dos 72 personagens: somente duas geometrias candidatas e Pintada. O fallback de produção deve ser a figura frontal original com pet independente.

Nada foi modificado no repositório real. O pacote não implementa o fluxo completo nem altera gameplay; o prompt descreve essa integração futura.
