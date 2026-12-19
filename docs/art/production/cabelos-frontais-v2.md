# Vida de Dev — revisão dos cabelos frontais V2
**Data:** 19/12/2026. **Estado do pacote na entrega:** arte candidata. **Estado atual:** integrado e aprovado visualmente pelo proprietário em 2026-12-19.

## Escopo e direção artística
O dono solicitou que os cortes longo e cacheado da criação de personagem sigam o padrão da prancha de cabeças traseiras do Posto de Trabalho V2. A revisão usa aquela prancha como referência, com mechas/acabamento de pixel art compatíveis, longos ondulados na altura da nuca/ombros e cachos agrupados em volumes naturais. Não usa cabelo liso em blocos verticais nem cachos desenhados como arabescos repetitivos.

Quatro cortes: masculino longo/cacheado e feminino longo/cacheado, com 2 camadas (traseira/frente) e 2 máscaras por corte, totalizando 16 PNGs. Somente estes quatro IDs recebem a nova arte. Cabeças, rosto, pupilas, expressão, outros cortes, acessórios, roupas, corpos, anatomia, saves, regras e os PNGs V1/V2A/V2 das poses de costas permanecem intactos.

## Contrato e importação
Raiz separada: `assets/art/personagem/paper/cabelos_frontais_v2/`. O manifesto contém os quatro pares e caminhos relativos. Distribuir também a documentação, referências e dois verificadores nos diretórios do ZIP. Não pressupor o caminho dos componentes existentes; mapear os quatro IDs reais do catálogo frontal para o novo par de camadas, preservando os assets antigos para rollback. A mudança deve valer em todas as cenas que utilizam FiguraPersonagem: criação, laboratório, home, escritório, entrevista etc., sem criar um compositor adicional.

- Canvas 128×256 RGBA, alpha binário, sem escala runtime, sem mipmaps, filtro Nearest, import PNG lossless.
- Âncoras lógicas de referência: M pupilas (57,48)/(72,48), F (57,48)/(71,48). A arte é alinhada ao par de pupilas atual informado. A cabeça feminina no ZIP histórico usado como manequim de preview era ligeiramente deslocada à esquerda; foi aplicado +2 px horizontal apenas ao manequim de preview. A cabeça real do jogo não deve ser movida nem alterada por causa deste pacote. Compare o alinhamento com as cabeças reais e ajuste os caminhos/offset apenas se necessário, preservando a mesma âncora entre as duas camadas.
- Ordem lógica: cabelo traseiro antes do corpo; cabelo frontal depois de barba/bigode e antes dos óculos, conforme compositor real. Não substituir cabeça ou rosto pelo raster da prancha fonte. A arte entregue contém apenas pixels de cabelo. A paleta Pintada original está preservada nos arquivos PNG da revisão.
- Máscaras RGBA: R e B zerados; alpha idêntico ao sprite; G=0 preserva pixel; G=64/96/128/144 aplicam a cor selecionada × G/128 com clamp. Usar a mesma cor em ambas as camadas e manter repaint/cache existentes.
- Aplicar em ambas as camadas o deslocamento de altura já existente (baixo +14, médio 0, alto -14 px) e o deslocamento de respiração da cabeça (-1px na inspiração), sem modificar a lógica da respiração, piscar/fala/expressões ou reduzir movimento. Não se altera a sola. Não aplicar segundo offset de altura nem escala. A bbox do cabelo mais alto começa em y15; com alto -14 e inspiração -1 chega a y0 sem recorte.
- Curto e raspado/careca ficam como atualmente. Não mexer em códigos dos saves ou criar novas opções de seleção com nomes duplicados.

## Validação e aceite
Em ambiente isolado: Python verificou 16 PNGs, 4 cortes, 24 combinações de deslocamento (3 alturas × 2 estados de respiração × 4 cortes) sem recorte; alphas, mapas, paleta e pupilas protegidas. Godot 4.8 carregou os 16 PNGs sem falhas. Os previews são composições offline com os sprites históricos da coleção aprovada, não capturas do projeto real. A prancha de referência de frente é arte nova gerada a partir das cabeças e dos cabelos traseiros; o processamento isolou pixels capilares, manteve o rosto existente e separou as camadas.

No projeto real, execute:
```sh
python3 tools/validar_cabelos_frontais_v2.py
godot --headless -s tools/verificar_assets_cabelos_frontais_v2.gd
python3 tools/validar_paper.py
godot --headless --import
godot --headless -s tests/rodar_testes.gd
```
Adicione/atualize teste específico do resolvedor e compare com o baseline real. Valide quatro cortes × 72 conjuntos aplicáveis por sexo (36 por sexo), ou 144 combinações de roupa/físico/altura/cortes; depois recolorações, acessórios, expressões, estados de respiração e a tela de criação. Capture montagem frontal em Godot, antes/depois, todos os cortes e cabelos em diferentes cores, e compare com a pose traseira. Não marcar como aceite visual até confirmação do dono. Essa confirmação chegou em 2026-12-19. Se alguma sobreposição ou âncora divergir, conservar o antigo como fallback e reportar o caso antes de trocar o padrão.
