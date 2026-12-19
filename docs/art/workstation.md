# Posto de trabalho

O que está na cena hoje:

- Antes da entrada e no trajeto, o ambiente da sala ou da casa.
- No quadro e no desafio, o desktop `ComputadorTrabalho`, com Tralha e Zlack.
- Na daily, justificativa, onboarding e interrupção, o desktop some e a sala mostra os personagens.
- No home office, colega ou chefe pode aparecer como retrato dentro do monitor durante essas conversas, se a combinação for paper doll.
- O desafio pode mostrar um recorte do rosto de quem joga.

A pose padrão desses personagens de conversa continua a frontal em pé, com respiração.

## Estação de costas

A estação mede 240×256. O personagem mede 128×256 e entra em (52, 0), com os pés em (116, 244). Mobília nas coordenadas do manifesto V1, escala 1. Ordem: mesa, monitor, caneca, teclado, mouse, personagem, cadeira. O sprite completo e as camadas não são desenhados juntos. Recoloração reusa `PaperDoll.recolorir`. Calçado não tem mapa.

Digitação segue a cadência do manifesto e só mexe nos dedos. Parado e reduzir movimento mostram `base`. A pausa da árvore congela o relógio. O quadro não entra no save.

`PostoV1` consulta V1, V2A e V2. `PostoTrabalho` continua o único compositor e o único relógio. Aparência sem arte permanece no desenho frontal. O resolvedor não escolhe um preset parecido.

## Piloto V1

Arte em `assets/art/personagem/paper/posto_v1/`. O manifesto ainda registra `piloto_artistico_nao_integrado`; o estado no jogo é outro: os arquivos estão importados e o laboratório monta a estação.

Presets:

- Homem, corpo médio, altura média, moletom, cabelo cacheado.
- Mulher, corpo médio, altura média, camisa social. O manifesto chama a roupa de `social`. O catálogo usa `camisa`.

Sem óculos, barba ou outro acessório. Esses dois defaults continuam nos sprites V1.

## Lote V2A

Arte em `assets/art/personagem/paper/posto_v2a/`. 240 PNGs. A mobília não foi copiada: o manifesto aponta `mobilia_raiz` para o V1, e o validador confere os seis hashes.

Oito presets, todos com altura média, camiseta, sem barba, bigode ou óculos:

- Homem magro, médio, musculoso e gordo, cabelo cacheado.
- Mulher magra, média, musculosa e gorda, cabelo curto.

As chaves do manifesto (`m_magro`, `f_gordo` e as outras) não são ids do catálogo. O resolvedor lê sexo, físico, altura, roupa e cabelo de cada pose. O texto `sem` do manifesto vira a ausência `nenhuma` do catálogo.

Esses oito defaults continuam nos sprites V2A.

## Lote V2

Arte em `assets/art/personagem/paper/posto_v2/`. 2328 PNGs. O manifesto tem 72 poses, uma por geometria: sexo × físico × altura × roupa. Dez poses apontam `legado` para o V1 ou o V2A. As outras 62 têm sprite próprio.

Quando a aparência coincide com um dos 10 defaults, o resolvedor devolve o id antigo e o compositor usa o sprite aprovado. Qualquer outra combinação suportada usa o id V2 da mesma geometria, no formato `sexo_fisico_altura_roupa`, com `social` no manifesto e `camisa` no catálogo.

Cabelos do posto: careca, curto, longo e cacheado. `raspado` vira `careca`. Cabelo padrão do default: cacheado no homem, curto na mulher. Fora desse padrão, ou com barba, bigode ou óculos, a montagem é modular:

1. `pele_sem_cabeca` sempre em `posto_v2`.
2. Roupa, calça e calçado no quadro da geometria, pela raiz indicada no frame.
3. Cabeça modular 64×64 na âncora do pescoço.
4. Barba, bigode e óculos, com deslocamento por cabelo.

Barba longa já inclui bigode. Mulher com barba ou bigode, `cavanhaque` e `baguncado` não têm arte de costas: `preset_de` devolve vazio.

A altura sentada desloca o tronco em ±7 px. A pose frontal continua em ±14.

## Laboratório e sala

O Character Lab liga o modo Posto por opção. Os botões V1 M, V1 F e os oito V2A mostram o preset de demonstração. Fora desses botões, o laboratório usa a aparência atual, a mesma da criação. Dá para recolorir pele, cabelo, roupa e calça, voltar à Pintada, desligar camada, digitar, pausar, reduzir movimento e ver âncoras. Sem pose válida, a nota registra o fallback e o laboratório não troca por outro preset.

No expediente, a sala troca o desenho em pé pela estação quando `PostoV1.preset_de` reconhece a aparência, a sala está visível e a fase não é trajeto, daily, justificativa, onboarding nem interrupção. Enquanto o posto aparece, o painel da sala passa de 236 para 240 de largura. Quadro e desafio continuam no `ComputadorTrabalho`. A daily e a entrevista não recebem a estação no lugar do rosto.

## Capturas e aceite

Capturas do Godot em 2026-12-19, com `godot -s tests/verificar_posto_v2.gd -- --capturas`:

- `/tmp/posto-v2-frente-{m,f}-{longo,cacheado}.png`
- `/tmp/posto-v2-costas-{m,f}-{longo,cacheado}.png`
- `/tmp/posto-v2-fisico-{m,f}-{magro,medio,musculoso,gordo}.png`
- `/tmp/posto-v2-altura-f-{baixo,medio,alto}.png`
- `/tmp/posto-v2-roupa-m-{camiseta,moletom,camisa}.png`
- `/tmp/posto-v2-acessorios-m.png`, `/tmp/posto-v2-cores-f.png`, `/tmp/posto-v2-digitando.png`, `/tmp/posto-v2-lab-v1-longo.png`
- quadros `/tmp/posto-v2-digitacao-0.png` a `4.png` e o GIF `/tmp/posto-v2-digitando.gif`
- pranchas `/tmp/posto-v2-prancha-cabelos-frontais.png`, `/tmp/posto-v2-frente-costas.png`, `/tmp/posto-v2-prancha-fisicos.png`, `/tmp/posto-v2-prancha-altura-roupa.png`

Cópias em `_arquivo_local/relatorios_validacao/`. O pacote de revisão visual é `_arquivo_local/vida-de-dev-aceite-visual-v2.zip`. Nas capturas revisadas, pés na sola, mãos sobre o teclado, cadeira sobre o tronco e monitor com código. Os quatro cabelos frontais novos assentam na cabeça aprovada, com olhos visíveis. Recoloração de pele, cabelo e roupa aparece na pose de costas. Barba longa e óculos aparecem no perfil.

O proprietário aprovou visualmente o Posto de Trabalho V2 e os cabelos frontais em 2026-12-19. A pose frontal de programar continua reprovada. Caminhada e café continuam fora.
