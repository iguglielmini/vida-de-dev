# Contrato de arte — Menu Inicial V2

Status: integrado no jogo como candidato. O aceite visual do proprietário ainda não está registrado. Direção: noite urbana aconchegante em pixel art, personagem de moletom vermelho programando no terraço, livro, café e gato laranja. O objetivo é preservar o conceito da segunda referência fornecida, não substituir o estilo dos personagens Paper Doll ou alterar a arte do V2 de trabalho.

## Arquivos e espaço de coordenadas
- Namespace exclusivo: `assets/art/menu/inicial_v2/`.
- Canvas: 844×390, resolução lógica, landscape, sem escalas fracionárias internas.
- PNGs de elementos com transparência; fundo opaco. Filtro Nearest, sem mipmap.
- Coordenadas de destino são os cantos superiores esquerdos dos PNGs; nenhum pivô ou reposicionamento entre quadros.
- `manifesto.json` é a fonte de verdade dos caminhos, tamanhos, z-order, posições e duração individual de quadros.
- O ambiente (céu, cidade, lua, vegetação, muro) é uma única camada opaca, sem personagens e sem textos.
- Livros, copo, dev, corpo do gato, rabo e vapor são camadas separadas.
- Personagem da abertura é arte decorativa única, não uma representação da aparência do save; sua pose é especial, sentada de costas com notebook. Não altere FiguraPersonagem, PostoTrabalho, Paper Doll ou os assets já aprovados.

## Composição
| Camada | Origem lógica |
|---|---|
| Fundo | 0,0 |
| Livros | 34,301 |
| Café | 76,270 |
| Dev com laptop | 113,146 |
| Gato corpo | 269,238 |
| Gato rabo | 269,238 |
| Fumaça | 81,232 |

A base dos elementos se assenta na borda superior do muro (y≈330). O rabo é desenhado sobre o corpo; o vapor sobre o copo. UI acima da arte; sem capturar gestos de toque nas imagens.

## Animações independentes
- **Dev:** 4 quadros, 570 ms por ciclo (180/120/150/120 ms). Mãos e dedos movem-se perto do teclado; pequeno cursor muda no display. Cabelo, corpo, contorno, posição e laptop permanecem estáveis. Não é animação de corpo inteiro.
- **Gato:** corpo fixo, 8 quadros de rabo, 1.810 ms por ciclo (350/220/180/180/300/180/180/220 ms). Base do rabo fixa; ponta sobe e volta com pequenas deflexões. Quadros simétricos no retorno são intencionais.
- **Café:** 12 quadros, 1.680 ms por ciclo (140 ms cada). Pluma pixelada ondula e se dissipa, sem mover o copo.
- Cada trilha tem sua própria fase e duração. Pause com a cena/jogo. Ao reduzir movimento, apresentar quadro 0 das três trilhas e não avançar o relógio. Não sincronizar/resetar por hover ou save.

## Interface
- Logo recortado da referência original para transparência: x222 y21, 400×50.
- Subtítulo vivo centralizado em x222 y72 área 400×22.
- Painel decorativo escuro contornado com cantos em degraus: x422 y104, 308×205.
- Opções na ordem Continuar, Novo jogo, Opções, Sair. Linhas lógicas y120/185/224/263. Linha ativa dourada, seta e texto escuros. Demais textos creme. Divisórias discretas.
- Resumo de save real em área x454 y157, 260×22, nunca gravar exemplo no PNG.
- Rodapé preserva versão real e indicação de toque/controle conforme entrada. Usar fonte VT323 do jogo. A prévia raster tem fonte aproximada e save fictício.
- Área segura mobile: mantenha painel e ações dentro do safe area, com canvas inteiro preservado; barras laterais/letterbox quando necessário, sem cortar o gato, dev, título ou menu. Tamanho dos alvos deve ser suficiente para toque; use o maior retângulo de ação compatível com as linhas e confirme em dispositivos reais.
- O demo apenas mostra navegação visual e emite sinal. Fluxos reais permanecem no menu do jogo.

## Critérios de aprovação
Composição legível e coerente com a segunda referência; pés/base sentados no muro; laptop visível, sem deslocamento de corpo; cauda presa, sem buraco/disjunção; vapor nascendo no bocal; menu interativo, dados de save e versão reais; ausência de regressões no jogo; validar redução de movimento, pause, landscape e safe area real. A aprovação artística e visual do runtime é do Ítalo.
