# Contrato visual — Pets V2

Status: candidato a aprovação visual. A arte está integrada no jogo como candidato. O aceite do proprietário ainda não foi registrado. O objetivo é substituir apenas a arte simplificada dos pets existentes por pixel art refinada, no padrão dos personagens frontais e do gato da abertura aprovada.

## Catálogo

| Espécie | Identidade | Direção visual |
|---|---|---|
| Cachorro | Caramelo | vira-lata de porte médio, pelo dourado/caramelo, orelhas expressivas |
| Cachorro | Pug | bege, máscara escura, corpo compacto, cauda enrolada |
| Cachorro | Golden | Golden Retriever dourado, maior porte, orelhas caídas e pelagem longa |
| Cachorro | Salsicha | dachshund castanho, corpo longo, pernas baixas |
| Gato | Laranja | tabby alaranjado com listras mais escuras |
| Gato | Frajola | preto e branco, peito e patas brancas |
| Gato | Siamês | pelo creme com extremidades escuras e olhos azuis |
| Gato | Persa | cinza, volumoso e arredondado, pelagem longa |
| Peixe | Peixinho | dourado/laranja, água, vidro e planta em aquário redondo |

Sem pet é ausência de textura. Não criar sprite invisível de uma nova espécie. Nomes acima são nomes de arte; identifique e preserve os IDs reais existentes no código/save.

## Especificação de sprites

- `sprites/<arte>.png`: canvas RGBA 128×112, transparência, centro horizontal no x=64, ponto de apoio no y=104 (último pixel visível y=103).
- `icones/<arte>.png`: canvas RGBA 80×80, mesmo desenho derivado do sprite, centralizado e enquadrado em margem máxima de 8 px por lado. Escala de cartão independente da escala de cena; não usar o ícone no lugar do pet no palco.
- O personagem de referência tem canvas de 128×256 com os pés em y=244. Posicione o pet em relação ao mesmo chão na cena; seu ponto de apoio não depende da altura do humano.
- Tamanho físico distinto: Golden é maior que Caramelo; Pug é mais baixo e compacto; Salsicha é comprido e baixo; gatos são menores, Persa tem maior volume de pelagem. O aquário é objeto independente, com a base assentada no chão na prévia.
- Renderização pixel art: filtro Nearest em todo caminho de exibição; manter proporção; evitar blur, interpolação linear, escala horizontal/vertical diferente e recorte da cauda/patas.
- `manifesto.json` lista as nove artes, tamanhos, bounding boxes e âncora. Não é um catálogo de gameplay nem uma migração de saves.
- Os sprites não têm cenário, sombra de contato incorporada, textos ou acessórios externos. Efeitos, chão e UI existentes continuam em suas camadas.
- Gatos são retratados sentados, cachorros em pé, peixe no aquário. Esta entrega não inclui quadros de animação, rotações, caminhada ou versões traseiras.

## Critérios de aceite

Visual coerente com personagem Paper Doll e abertura; raças imediatamente distinguíveis; ícones e prévia mostram o mesmo desenho; cachorro/gato assentados no chão sem flutuar; nenhuma borda cortada; aquário inteiro; fundo transparente; seleção, texto, nome e regras de pet intactos; sem regressões no save, casa ou outras cenas.
