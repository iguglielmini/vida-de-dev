> Contrato da entrega original. O comportamento em uso está na documentação atual de `docs/art/`.
> Este arquivo preserva o pedido do pacote. Pacotes novos entram em `_arquivo_local/pacotes/recebidos/`.

# Vida de Dev — Coleção da arte aprovada

## Importação
Descompacte na raiz do projeto. Os arquivos ficam em `assets/art/personagem/paper/colecao_aprovada/`, sem substituir a coleção antiga. `colecao.json` contém os caminhos relativos e o contrato de uso.

## Conteúdo
- Sete sprites completos estáticos extraídos da referência aprovada, alinhados ao canvas e à sola. São presets visuais, não camadas personalizáveis.
- Seis conjuntos modulares (masculino/feminino × camiseta/moletom/social). Cada conjunto tem corpo (pele visível), roupa, calça e calçado. A cabeça, cabelo e acessórios são independentes.
- Duas cabeças, dois cabelos curtos, bigode clássico, barba curta, barba longa e dois óculos. Careca/sem acessório: ausência de camada.
- Máscaras de cor. Renderize o PNG original se não houver alteração de cor para preservar o sombreamento de referência.

## Importante sobre a modularidade
A prancha aprovada foi gerada como imagem raster, sem camadas. A produção deste pacote extraiu os personagens, removeu o fundo, ajustou a escala de maneira uniforme, reduziu a paleta sem dithering, separou pixels visíveis em camadas e desenhou armações dos óculos. Não foi possível recuperar a anatomia oculta sob as roupas. Por isso, cada roupa tem seu próprio conjunto de corpo visível, roupa, calça e sapato. Ao trocar a roupa, troque o conjunto todo de forma atômica, mantendo cabeça, cabelo, barba, bigode, óculos e cores. Não misture braços ou calças de conjuntos diferentes sem teste. O preset xadrez é completo e tem barba longa fixa: não o anuncie como roupa modular.

## Integração
Canvas 128×256 RGBA, sola em y244, sem deslocamento por camada; filtro Nearest, escala inteira, sem mipmaps, compressão lossless. Reutilize o Paper Doll existente: adicione um resolvedor de caminhos baseado no manifesto (não um segundo compositor). Escolha o conjunto via sexo e roupa. As novas cabeças reproduzem a referência aprovada; preserve as antigas e permita comparação. Use os mapas e as regras de ordem já existentes. Barbas incluem bigode, portanto o bigode separado é opção sem barba.

## Limites
Não é a conclusão dos 27 assets do manifesto V2: a coleção tem outra estrutura, em namespace separado. Não inclui tipos físicos adicionais, outras alturas, cabelo longo/cacheado nem animações. A camisa xadrez existe apenas no preset. A validação técnica não certifica encaixes/recoloração dentro do Godot; teste todos os looks e acessórios antes de substituir o padrão.
