# Personalização

Confirmado em arquivos e habilitado quando o PNG existe:

| Traço | Opções integradas |
|---|---|
| Sexo | masculino e feminino |
| Corpo | magro, médio, musculoso, gordo |
| Altura | baixo, médio, alto |
| Roupa | camiseta, moletom, camisa social |
| Cabelo | raspado (`careca`), curto, longo, cacheado |
| Barba | nenhuma, curta, longa |
| Bigode | só quando o estilo é `bigode` |
| Óculos | sim, nos dois sexos |
| Cor | pele, cabelo, roupa, calça e calçado, por máscara |

São 72 conjuntos de corpo: 2 × 4 × 3 × 3. Cabelo longo e cacheado têm duas camadas. A de trás entra antes do corpo. A da frente entra depois da barba e do bigode, antes dos óculos. Os quatro cortes longo e cacheado usam `cabelos_frontais_v2/`, aprovados pelo proprietário em 2026-12-19. Trocar um estilo remove o arquivo anterior daquela camada. Há um caminho por camada. A mesma aparência, quando tem arte de costas, aparece no posto sem troca de preset.

Barba curta e longa já incluem bigode. O bigode independente não é desenhado por cima delas. `cavanhaque` não tem arquivo e continua como falta. Camisa xadrez é referência fundida, não peça modular. Polo e blazer existem na lista de ids e não têm conjunto modular.

A criação consulta `CatalogoPaper.opcoes_corpo`, `opcoes_altura`, `opcoes_peca`, `opcoes_cabelo` e `opcoes_barba`. Cada opção traz se o PNG existe. Opção sem arquivo continua na lista, marcada como falta, e não pode ser escolhida como se estivesse pronta. Não habilite uma opção com fallback silencioso.

Olho, sobrancelha e boca como camadas separadas não estão integrados. A cor dos olhos pintada na cabeça acompanha a expressão.
