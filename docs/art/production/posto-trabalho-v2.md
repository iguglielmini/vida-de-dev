# Vida de Dev — Posto de Trabalho V2 completo
**Data:** 19/12/2026. **Status do pacote na entrega:** arte candidata validada offline. **Status atual:** integrado e aprovado visualmente pelo proprietário em 2026-12-19. Os dez presets V1/V2A permanecem iguais.

## Conteúdo e dependências
Instalar junto aos Postos V1 e V2A já integrados, sem substituir qualquer arquivo de suas coleções ou da coleção frontal. A raiz nova é `assets/art/personagem/paper/posto_v2/`. Sua versão de manifesto é diferente das anteriores e oferece uma composição modular explícita.

- 72 geometrias: 2 sexos × 4 físicos × 3 alturas × 3 roupas.
- 10 defaults referenciam V1/V2A (8 camisetas V2A, M médio moletom e F médio social V1); 62 são novos defaults candidatos.
- 216 quadros default no catálogo (72 × 3); 186 quadros novos.
- 2.328 PNGs novos: 1.860 sprites/camadas/mapas de novos defaults (62 × 3 × 10), 432 peles sem cabeça e mapas (72 × 3 × 2), 28 PNGs de cabeças e cortes, 8 PNGs de acessórios.
- Quatro cortes por sexo: careca, curto, cacheado e longo. As oito cabeças são locais 64×64; careca não tem uma camada de cabelo transparente falsa.
- Acessórios: barba curta e longa, bigode clássico, óculos para M/F. Longa inclui bigode; o bigode separado não é empilhado por cima da longa. Barba e bigode são visíveis apenas no contorno da face, como pede a perspectiva. As cinco peças são sprites locais com deslocamento por corte.
- 2.016 combinações teóricas de opções: 36 M × 4 cabelos × 3 barbas × 2 bigode × 2 óculos = 1.728; 36 F × 4 cabelos × 2 óculos = 288. Esse número representa entradas de configuração, não necessariamente aparências pixel a pixel distintas, especialmente barba longa + bigode. Validar restrições do catálogo real antes de anunciar como cobertura integrada.
- Mobília V1: seis arquivos por referência, com SHA-256 e posições preservadas.

## Composição
Manifesto: `assets/art/personagem/paper/posto_v2/manifesto.json`.
O ID da pose é uma chave do pacote, não um ID de save. Resolver quatro campos semânticos sexo/fisico/altura/roupa, normalizando IDs reais (inclusive camisa/social, raspado/careca e ausência de acessórios). Desconhecidos devem continuar com fallback frontal. Não usar correspondência parcial.

Canvas de corpo 128×256, pés na âncora (64,244), sola em y244. Estação 240×256; corpo em (52,0), pés (116,244). Ordem mesa → monitor → caneca → teclado → mouse → personagem → cadeira. Nearest, pixel inteiro, escala 1, PNG lossless sem mipmaps/Fix Alpha Border. Não modificar a mobília.

### Caminho default
Quando cabelo = cabelo_padrao, barba = sem, bigode ausente e óculos ausentes, carregar o frame `sprite` pela raiz indicada em `frames[frame].raiz`, se Pintada; caso haja cor customizada, recompor as cinco camadas do mesmo frame (pele/cabelo/roupa/calca/calcado), cada uma usando sua máscara quando disponível. Nunca renderizar também o sprite completo. V1 e V2A são referências, não arquivos duplicados. Chaves de raízes estão em `raizes`.

### Caminho modular
1. Selecionar geometria e frame de digitação. Usar `pele_sem_cabeca` e `pele_sem_cabeca_mapa` **sempre na raiz posto_v2**, mesmo se o frame default é legado.
2. Compor pele sem cabeça, roupa, calca, calcado, usando os demais caminhos relativos à raiz do frame. Não desenhar cabelo/pele default nem o sprite completo.
3. Resolver `cabecas[sexo + "_" + cabelo]`, carregar pele e seu mapa, depois cabelo e mapa se não nulos; posicionar em `ancora_pescoco - [32,52]` do corpo. O ponto permanece fixo nos três frames.
4. Acessórios opcionais em ordem barba → bigode → óculos. Posicionar em top-left da cabeça + `deslocamento_por_cabelo[cabelo]`. A chave do bigode clássico é `m_bigode_bigode`; `oculos` usa a chave de sexo. Usar apenas IDs de acessórios confirmados no catálogo real. A barba longa tem bigode integrado, não renderizar bigode separado sobre ela, mas não alterar o save. No caminho modular a cabeça de corte padrão usa a variante modular para encaixes dos itens.
5. Aplicar cor antes da composição, máscara G=0 preserva original; G=64/96/128/144 aplica clamp(cor × G/128). R/B=0, alpha igual ao sprite. Cor do cabelo também colore barba e bigode; calçado e óculos mantêm PNG original. Pintada = sem tint. Para toggles de laboratório, as camadas devem ser ativadas independentemente; não misturar sprite completo e camadas. Cache por aparência/cor/frame, sem I/O por tick.

### Altura e animação
As alturas são artes raster derivadas offline por deslocamento progressivo da região superior da pose média: baixa +7 px, média 0, alta -7 px no topo da cabeça, convergindo à posição média antes das mãos. A diferença sentada é menor que ±14 da coleção frontal, por manter a altura da cadeira/teclado. Mãos, pernas, assento e pés (região y≥139) permanecem idênticos. Não fazer deformação em runtime.

Cadência original: base 180ms → esq 120ms → base 150ms → dir 120ms. A flexão local das pontas dos dedos ocorre apenas na região das mãos; cabeça e todos os acessórios permanecem imóveis. Parar/reduzir movimento retorna à base; pausa usa o contrato atual do V1. Reutilizar relógio e compositor únicos do PostoTrabalho.

## Procedência e limitações
Pranchas de moletom, social, cabeças e acessórios geradas por IA a partir da referência artística aprovada; recorte, normalização raster Nearest, segmentação, máscaras de paleta, variações de altura e quadros foram processados offline. Os 10 presets aceitos não foram redesenhados. Novas roupas seguem o mesmo estilo visual e a pose, mas são nova arte e podem ter diferenças sutis de traçado. Cabeças modulares são estudos novos harmonizados com a pose; barba/bigode ficam pequenos na perspectiva. Ações de levantar, caminhar, sentar e mudanças de rosto/expressão não fazem parte do pacote. Não foi acessado o repositório Godot real do jogo: não há alteração automática de GDScript, cenas, save, UI ou schema. O aceite visual das imagens do compositor offline não equivale a aceite visual do runtime integrado.

## Verificação
Na raiz do jogo, depois de distribuir o ZIP:
```sh
python3 tools/validar_posto_v2.py
python3 tools/validar_posto_v2a.py
python3 tools/validar_posto_v1.py
godot --headless -s tools/verificar_assets_posto_v2.gd
godot --headless --import
godot --headless -s tests/rodar_testes.gd
```
Validador Python 3.10+ com Pillow; uso local com `--v1-root` e `--v2a-root` se necessário. O relatório offline registra 2.328 PNGs novos e 6.048 quadros de opções verificadas. O script GDScript isolado carregou 2.634 PNGs únicos (novos+V1+V2A), sem falhas. Não afirma integração no Godot real nem validação visual de todas as combinações; capturas do laboratório real ainda devem ser obtidas.

Confira `referencia/posto_trabalho/v2/`: pranchas de cada roupa nas três alturas, cabelos e acessórios, exemplos Pintada e recoloridos, GIF e pranchas-fonte.
