> Contrato da entrega original. O comportamento em uso está na documentação atual de `docs/art/`.
> Este arquivo preserva o pedido do pacote. Pacotes novos entram em `_arquivo_local/pacotes/recebidos/`.

# Vida de Dev — Posto de trabalho V1 (piloto)
Data da referência: 17 de dezembro de 2026.

## Objetivo
Validar a arte de programação em três quartos de costas, com o monitor à vista. Esta é a conversão da prancha artística modular aprovada em uma nova coleção de sprites. **Não substitui o Paper Doll frontal nem o desktop interativo.**

## Importação
Descompacte este ZIP na raiz do projeto. Confira conflitos antes de copiar; todos os assets de jogo ficam no namespace novo `assets/art/personagem/paper/posto_v1/`. O arquivo `manifesto.json` registra caminhos, dimensões, posições, camadas, máscaras e cadência. Não renomeie o diretório da coleção já instalada. Em caso de conflito com um pacote piloto anterior, preserve a versão em uso e importe em diretório temporário para comparar.

O ZIP inclui:
- 2 presets: homem médio, moletom, cabelo cacheado; mulher média, camisa social, cabelo curto. Ambos sem acessórios desenhados.
- 3 quadros por preset: base, digitar_esq, digitar_dir (6 PNGs completos).
- 5 camadas visíveis por quadro (pele, cabelo, roupa, calça e calçado; 30 PNGs). As camadas são um recorte de pixels visíveis, sem anatomia oculta.
- 4 mapas de recoloração por quadro (24 PNGs): pele, cabelo, roupa, calça.
- 6 sprites de cenário independentes: mesa, monitor com editor fictício, caneca, teclado, mouse com mousepad e cadeira.
- Prévia de composição, recoloração, GIF de digitação e prancha artística original.
- Ferramenta de validação exclusiva do piloto, sem alterar o validador do Paper Doll existente.

## Contrato técnico
- Personagens e máscaras: 128×256, RGBA, alpha binário 0/255, sola em y=244, âncora (64,244), até 48 cores opacas por sprite completo. Os pés estão distribuídos ao redor da âncora.
- Composição piloto: 240×256. Âncora do posto (116,244). Coordenadas top-left inteiras indicadas no manifesto. Mobiliário tem dimensões nativas próprias; não é camada corporal de 128×256.
- Renderização: Nearest, sem mipmaps, compressão lossless, sem Fix Alpha Border, ampliação inteira conforme palco; escala do componente = 1.
- Ordem: mesa, monitor, caneca, teclado, mouse, personagem, cadeira. A cadeira cobre parte do tronco como na referência. Não reutilize a mesma ordem para uma nova cadeira sem conferir visualmente.
- Para cada pose, desenhe o sprite completo OU as 5 camadas, nunca os dois simultaneamente. A composição das 5 é idêntica byte a byte ao sprite completo.
- Máscaras: RGBA com R/B zero; alpha idêntico à camada; G=0 preserva pixel original; G=64/96/128/144 aplica cor × G/128, clamp 0–255. 'Pintada' não passa pelo mapa. O calçado é pintado/fixo. As máscaras foram segmentadas dos pixels visíveis e conferidas em duas recolorações de exemplo, não em todas as paletas do jogo.
- Digitação: base 180 ms → esq 120 ms → base 150 ms → dir 120 ms → repetir somente quando digitando. Em repouso e com reduzir movimento: base. Pausa: congela o relógio visual ou volta à base, seguindo o comportamento da figura existente.
- Os quadros de digitação são derivados da pose aprovada por flexão de 1 pixel nas pontas dos dedos, não quadros de um movimento amplo de braço. A cabeça, o tronco, as pernas, os pés e o ambiente não se movem. Nenhuma nova informação deve ir para o save.

## Limite de escopo
Ainda não é a cobertura dos 72 conjuntos, nem de barba, óculos, careca, outros cabelos, roupas, físicos/alturas, caminhada ou sentar/levantar. A geometria dos dois presets é fixa; recoloração não troca corte ou tipo de roupa. Não use uma aparência fixa diferente da aparência selecionada. Nunca substitua ausência de PNG por outro modelo parecendo que a opção foi atendida. Uma pose traseira também não deve receber os quadros frontais de rosto, piscar ou fala do Paper Doll.

A arte foi extraída da prancha aprovada, reduzida para pixels lógicos, com borda alpha binária e paleta dos personagens quantizada sem dithering. A escala da mobília foi ajustada no piloto para o encaixe com a mesa e mãos. O monitor mantém as cores da arte para preservar a legibilidade do editor fictício. Não houve alterações no código do projeto, nem execução do Godot nesta entrega.

## Validação
Na raiz do projeto:
```bash
python3 tools/validar_posto_v1.py
godot --headless --import
godot --headless -s tests/rodar_testes.gd
```
A primeira ferramenta usa Pillow e confirma RGBA/alpha, tamanho, paleta, camadas sem sobreposição, reconstrução exata, máscaras, chão e alterações de animação apenas nas mãos. Não substitui a conferência visual dentro do Godot.
