# Paper doll

Contrato em `assets/art/personagem/paper/prova.json`, lido por `ContratoPersonagem`.

- Canvas 128×256.
- Pés em (64, 244). Toda camada é um PNG do canvas inteiro, blitado em (0, 0).
- Tamanho errado é rejeitado. Não há redimensionamento.
- Alfa só 0 ou 255. Até 48 cores opacas. Importação sem compressão destrutiva, sem mipmap e sem `fix_alpha_border`.
- `paper/v1/` é o contrato anterior. Não é o renderizador atual.

Ordem, de trás para a frente:

`cabelo_tras`, `corpo`, `cabeca`, `calca`, `calcado`, `roupa`, `olhos`, `sobrancelhas`, `boca`, `barba`, `bigode`, `cabelo_frente`, `oculos`, `acessorio`.

Olhos, sobrancelhas e boca separados estão preparados no manifesto e não têm arte integrada. A cabeça aprovada já traz o rosto. Uma camada sem arquivo é ausência, não um retângulo substituto.

O deslocamento de altura vale só para cabeça, cabelo de trás, cabelo da frente, barba, bigode e óculos: baixo +14, médio 0, alto −14. Corpo, roupa, calça e calçado não se movem. Os pés continuam em (64, 244).

`CatalogoPaper.conjunto` troca o conjunto inteiro de corpo, calça, calçado e roupa conforme sexo, corpo, altura e peça. Os médios aprovados ficam em `colecao_aprovada/conjuntos/`. As outras combinações ficam em `variantes/`. A cabeça não vem desse conjunto.

Cabelo longo e cacheado, masculino e feminino, resolvem para `cabelos_frontais_v2/frente/` e `cabelos_frontais_v2/traseira/` quando o PNG existe. Se o arquivo novo faltar, o catálogo volta a `colecao_aprovada/cabelos/`, prefixo aplicado sobre `expansao_cabelos.json`. Curto e raspado não mudam. As duas camadas continuam no deslocamento de altura e no pixel da respiração.

`prova.json` aponta os oito obrigatórios de longo e cacheado para `cabelos_frontais_v2/frente/` e `cabelos_frontais_v2/traseira/`. Os PNG de rollback em `colecao_aprovada/cabelos/` permanecem. O fallback do catálogo continua usando esse rollback se o arquivo revisado faltar.

`PaperDoll` guarda cache de arquivo, de parte recolorida e deslocada, e da montagem completa. A chave inclui caminho, cor e deslocamento. Duas montagens iguais compartilham a textura. Uma cor diferente não. Não altere a imagem que saiu do cache.

`posicao_do_rosto` usa a âncora média dos olhos mais o deslocamento de altura. Não inclui o pixel da respiração, para o recorte não cancelar o movimento da cabeça nem deslocar os pés.
