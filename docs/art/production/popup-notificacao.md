# Popup de notificação

Estado: candidato. Aceite visual ainda não registrado.

Ícones: `assets/art/ui/popup/erro.png`, `alerta.png`, `info.png` e `sucesso.png`. Canvas 32×32, filtro Nearest, sem compressão destrutiva, sem mipmap, `fix_alpha_border=false`.

O componente `PopupNotificacao` usa o painel e os botões do tema local do Novo Jogo. Título em Press Start 2P, texto em VT323. O fundo escurece a cena. A abertura e o fechamento fazem fade curto. `reduzir_movimento` mostra a pose parada.

O popup só apresenta. `ValidacaoNovoJogo` decide o bloqueio do Novo Jogo. Os quatro tipos ficam prontos para reuso: erro, alerta, informação e sucesso.

Capturas: `/tmp/popup-notificacao-*.png`. GIF: `_arquivo_local/relatorios_validacao/popup_notificacao/popup-abrir-fechar.gif`.
