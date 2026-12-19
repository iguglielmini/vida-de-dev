> Contrato da entrega original. O comportamento em uso está na documentação atual de `docs/art/`.
> Este arquivo preserva o pedido do pacote. O ZIP entra em `_arquivo_local/pacotes/recebidos/`. Não descompacte na raiz.

# Vida de Dev — Posto de Trabalho V2A
Prancha artística aprovada em 18/12/2026. Lote A: quatro tipos físicos, altura média, camiseta.

## Instalação
O projeto deve ter o Posto V1 já integrado. Extraia o ZIP em `_arquivo_local/temporarios/posto_v2a/`. Todos os 240 PNGs novos ficam exclusivamente em `assets/art/personagem/paper/posto_v2a/`. A mobília V1 não é copiada nem alterada. A prancha, as composições, as recolorações e o GIF de demonstração ficam em `referencia/posto_trabalho/v2a/`, fora dos assets de jogo. O texto original do pacote citava `referencia/posto_v2a/`; a organização atual do projeto usa `referencia/posto_trabalho/v2a/`.

## Cobertura
Oito presets novos: M/F × magro/médio/musculoso/gordo, altura média, camiseta, cabelo cacheado masculino ou curto feminino, sem barba/bigode/óculos. A caneca, cadeira, monitor, mesa, teclado e mouse são os mesmos arquivos do V1. Somando os dois presets existentes, a cobertura acumulada será de 10 presets traseiros após integração. Não é a coleção completa de 72 combinações físicas/alturas/roupas nem todas as combinações de cabelo e acessórios.

- 24 sprites completos: 3 quadros por preset.
- 120 camadas: pele, cabelo, roupa, calça e calçado por quadro.
- 96 mapas: pele, cabelo, roupa, calça por quadro.
- 240 PNGs novos ao todo.
- Os sprites completos são iguais à recomposição sem recoloração das cinco camadas.
- As camadas são pixels visíveis segmentados da prancha, não a anatomia oculta; não são intercambiáveis entre físicos/presets.

## Contrato de composição
O manifesto fica em `assets/art/personagem/paper/posto_v2a/manifesto.json`. As chaves das poses são IDs do piloto, não IDs do catálogo. Use os campos descritos para resolver a combinação exata. Valide/normalize IDs reais de sexo/físico/altura/roupa/cabelo/ausência de acessórios no código. O valor textual 'sem' do manifesto é semântico; não assuma que seja o ID real de ausência no catálogo.

- Sprite corporal: 128×256 RGBA, alpha binário 0/255, máximo de 48 cores opacas.
- Composição: 240×256. Pés na âncora lógica (64,244); sprite em (52,0); âncora da estação (116,244). As solas terminam em y244.
- Ordem igual ao V1: mesa, monitor, caneca, teclado, mouse, personagem, cadeira.
- O objeto mobilia contém os caminhos e posições do V1. Resolva-os a partir de mobilia_raiz, não de raiz (que pertence ao V2A). O validador confere SHA-256 e contrato dos seis elementos.
- Renderização Nearest, posições inteiras, sem escala no sprite, importação lossless, sem mipmaps/Fix Alpha Border. Pode ampliar o palco de acordo com o padrão atual do jogo.
- Base 180 ms, esq 120 ms, base 150 ms, dir 120 ms. A animação altera somente pontas dos dedos, com flexão derivada de 1 pixel. Cabeça, corpo, pés e demais elementos permanecem imóveis. Parar ou reduzir movimento retorna à base. Respeite a pausa e reutilize o cache.
- Original Pintada: use o sprite completo. Se houver recoloração ou camadas desligadas, use as cinco camadas no quadro selecionado. Não empilhe o sprite completo com elas.
- Máscaras RGBA: R/B zero, alpha igual ao da camada. G=0 mantém original; G=64/96/128/144 multiplica a cor selecionada por G/128, com clamp. Calçado não tem máscara.

## Pedido de integração
Leia AGENTS.md, CLAUDE.md, README.md, os documentos do posto e o código atual antes de alterar algo. A implementação real mais recente é a fonte de verdade. Integre somente este lote, com oito novos presets de camiseta.

1. Preserve integralmente os arquivos do V1 e da coleção frontal. Os 240 novos PNGs estão no namespace posto_v2a. Não copie ou regenere a mobília V1, nem mude suas posições. Valide as seis dependências com `python3 tools/validar_posto_v2a.py`. Se o hash divergir, relate antes de substituir qualquer arquivo.
2. Reutilize a implementação atual de `core/posto_v1.gd`, `ui/posto_trabalho.gd` e `ui/figura_personagem.gd`. Evolua o resolvedor existente para consultar as duas coleções de poses, preservando a API e o comportamento já usados quando possível. Não crie um segundo compositor ou relógio paralelo. O manifesto do V2A possui oito chaves de pose, e os campos de cada pose descrevem a aparência; não assuma que a chave seja só o sexo. Resolva sprite/camadas pela raiz V2A e mobília pela `mobilia_raiz` V1. Não procure móveis dentro de posto_v2a.
3. São suportados M e F, 4 físicos (magro, médio, musculoso e gordo), altura média, camiseta, cabelo cacheado M ou curto F, sem barba, bigode ou óculos. Normalize os identificadores do manifesto conforme o catálogo real. Confronte todos os atributos geométricos relevantes. As cores são independentes. Conserve os dois presets V1, incluindo o mapeamento social→camisa. O acumulado é 10 presets traseiros exatos. Não invente cobertura de 72 combinações, pernas/perfis, alturas ou cortes.
4. Em combinação não coberta, preserve o desenho frontal já existente. Não renderize um preset substituto, não aplique escala sobre sprites nem tente reconstruir por geometria. As camadas do V2A são recortes visíveis para recoloração, não peças intercambiáveis. Carregue todas as camadas do quadro correto atomicamente. Pintada usa o sprite completo; camada desligada ou cor alterada usa apenas as cinco camadas e seus mapas. Calçado continua pintado. Nada de sprite duplo.
5. Composição idêntica ao V1. Use a cadência de digitação do manifesto; pausa, reduzir movimento e parar ficam na base como no V1. Preserve o cache. Sem alterações no schema/save.
6. No Character Lab, mantenha o modo Posto já integrado e adicione seletor claro de coleção/preset de demonstração. Exiba os oito novos mais os dois anteriores. Permita selecionar físicos M/F, recoloração independente, Pintada, camadas, digitação, pausa/reduzir movimento e âncoras. A opção de demonstração não se passa por personalização irrestrita.
7. Na sala do expediente, mantenha a regra V1: somente quando a sala e uma combinação exata estiverem ativas. Daily, onboarding, justificativa, interrupções, trajeto, entrevista e diálogos continuam em vista frontal. Não substitua desktop ou funcionalidade. Não mexa na economia, confiança, agenda, regras, save ou sistema de personagens frontal.
8. Teste cada um dos oito novos físicos, também os dois V1; ciclos de digitação/pausa/reduzir; recoloração; aparências divergentes; integridade dos caminhos; ordem das camadas; ausência de fallback incorreto; laboratório e sala. Capture imagens do Godot para os oito novos presets em 4 colunas × 2 fileiras, mais uma prancha recolorida e GIF de digitação. Se alguma pose não encaixar, mantenha experimental e reporte; nunca substitua a arte aprovada.

## Validação
```bash
python3 tools/validar_posto_v2a.py
python3 tools/validar_posto_v1.py
godot --headless --import
godot --headless -s tests/rodar_testes.gd
```
O script requer Pillow e Python 3.9+. Se a mobília V1 estiver em outro diretório de teste, use `--v1-root PATH` somente para validação local.

A arte foi gerada por IA em prancha raster e extraída para pixels lógicos por nearest, com alpha binário e redução de paleta sem dithering. A segmentação e o movimento foram derivados dos pixels visíveis; o visual de recoloração foi revisado em quatro paletas de exemplo, não exaustivamente. As prévias do ZIP são composições de PNGs, não screenshots do Godot.

## Limites e pendências
Sem novas alturas, roupas moletom/social dos outros físicos, cabelos careca/longo/outros cortes, barba, bigode, óculos, levantar/sentar ou caminhada. Não substituir aparência divergente por outro preset, não introduzir escala ou arte frontal sobre pose traseira. Preserve o fallback frontal e os dois presets V1. A cadeira oculta boa parte do tronco na perspectiva aprovada; a silhueta dos físicos permanece disponível na prévia sem cadeira.

Este limite descreve o lote V2A. O V2 posterior cobriu as 72 geometrias e foi aprovado pelo proprietário em 2026-12-19. Caminhada e café continuam fora.
