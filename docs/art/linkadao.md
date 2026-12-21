# Linkadão: identidade visual

Candidato a aceite visual. Gerado por `tools/gerar_identidade_linkadao.py`, que lê `data/linkadao/empresas_v1.json` e `integracao_v1.json`.

- Logos: `assets/art/linkadao/logos/<id>.png`, 32×32, RGBA. Selo com cantos em pixel, contorno escuro, luz em cima, sombra embaixo, duas iniciais em Press Start 2P 8 px e um glifo 9×9 do setor (moeda, sacola, carrinho, nuvem, play, controle, chip, antena, prancheta, lupa, balão, pino, pincel, livro, raio, escudo, chave, engrenagem). A cor sai de uma paleta de 12 tons pelo hash do id, então é estável.
- Marca: `assets/art/linkadao/ui/marca.png`, LINKADÃO em amarelo com sombra vermelha, no estilo do logo do jogo. O til é desenhado à mão porque a fonte o espreme.
- Ícones 12×12: busca, filtro, local, maleta, dinheiro, relógio, check, xis, voltar, estrela, pessoa, novo. Cone de manutenção 24×24 para o estado sem resultados.
- Os `.import` saem com compressão sem perdas, sem mipmaps e `fix_alpha_border=false`. O Godot completa uid e destino na primeira importação.
- Cores da tela: verde para vantagens, rosa para desvantagens, amarelo para ação e seleção, azul-noite e roxo no fundo.

Não usa logotipo, slogan ou layout de empresa real. A arte é provisória até a revisão do proprietário.
