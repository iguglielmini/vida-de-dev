> Contrato da entrega original. O comportamento em uso está na documentação atual de `docs/art/`.
> Este arquivo preserva o pedido do pacote. Pacotes novos entram em `_arquivo_local/pacotes/recebidos/`.

# Vida de Dev — expansão piloto: corpos e alturas

Descompactar na raiz do projeto. Não substitui nenhum PNG da coleção aprovada.

## Conteúdo
- 72 combinações de sexo (m/f), físico (magro/medio/musculoso/gordo), altura (baixo/medio/alto) e roupa (camiseta/moletom/social).
- 6 combinações médio/médio referenciam os conjuntos já existentes. As outras 66 são novos conjuntos, cada um com corpo visível, roupa, calça e calçado.
- 264 sprites corporais + 198 máscaras, todos 128×256 RGBA. Sola y244. Sem deformação de rosto.
- `assets/art/personagem/paper/colecao_aprovada/expansao_corpos.json` resolve as combinações.

## Integração
Preserve `colecao.json` e o compositor atuais. Leia o manifesto adicional com caminhos relativos ao diretório da coleção. A resolução do conjunto usa (sexo, corpo, altura, roupa). Use os quatro arquivos atômicos de cada look. A roupa e as máscaras corporais já incluem as variações de corpo e altura. Não aplique scale.x/scale.y nem outro deslocamento nessas camadas.

Desloque apenas cabeça, cabelo frontal/traseiro, barba, bigode e óculos (e respectivas máscaras, caso o processamento não seja local) verticalmente: baixo +14 px, médio 0 px, alto -14 px. Faça uma única translação inteira, sem redimensionar. O ponto dos pés fica (64,244). Para camadas de cabelo traseiro, renderize atrás do corpo.

As opções devem ser disponibilizadas somente se todos os arquivos do conjunto e os acessórios selecionados existirem. Preserve cores, valores salvos, fallback explícito de partidas antigas e integração FiguraPersonagem. Não habilite cabelos longos/cacheados: não fazem parte deste pacote.

## Como a arte foi feita e limites
Variações piloto foram obtidas por remapeamento local de pixels do raster aprovado, em regiões anatômicas, com nearest e a mesma transformação para cada máscara. Cabeças/cabelos/acessórios originais são reutilizados sem alterar pixels. O físico musculoso é representado por ombros/torso mais largos, não nova musculatura pintada à mão. A versão gorda ganha volume no abdômen/quadril. A altura redistribui comprimentos no tronco e pernas. Não é redesenho manual e pode exigir ajustes artísticos em determinadas combinações. As prévias são composições externas, não capturas Godot. O validador confirma formato e máscaras, não aprova estética. A duplicação intencional de calçados e outros elementos entre alturas é permitida. Não substituir os conjuntos médios aprovados.

## Validação
Foram utilizadas as funções validar e validar_mapa do validador V2 recebido do Grok. 264 sprites e 198 máscaras novos sem erros; sola de todos os calçados y244. Testes no Godot e aceite visual pendentes. Não inclui cabelos longos/cacheados, expressões ou animações.
