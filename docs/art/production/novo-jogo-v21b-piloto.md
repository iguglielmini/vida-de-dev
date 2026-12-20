# Contato físico — V2.1B piloto

A vitrine atual converte as âncoras da arte do estúdio em `AncorasPalcoNovoJogo`. A análise abaixo registra o diagnóstico da integração anterior. O aceite visual do palco ainda não foi registrado.

## Fonte de verdade observada

Repositório iguglielmini/vida-de-dev, branch feat/layout-melhorias, versão com os arquivos da integração candidata V2. Manifesto frontal `colecao_aprovada/expansao_corpos.json`: 72 looks. Manifesto do pet animado: sprites 128×112, âncora (64,104), orientação cachorro esquerda/gato direita. O catálogo usa altura `medio` (não `media`), roupa `camisa` no estado, com nome `social` no manifesto da arte. Novo piloto com chave `m_musculoso_alto_moletom`. Original frontal, cabeça, cabelo curto e barba longa foram obtidos por leitura do GitHub, verificados por Git blob SHA. Nenhum PNG original editado. As dependências exatas no lab são só prova.

## Análise do código atual e causas

- `Vitrine.apresentar_interacao` fixa `_usa_contato=false`; não é bug de fps, foi salvaguarda por ausência de alinhamento aceito.
- `Vitrine._posicionar_efeitos` usa coordenadas fonte diretamente e ignora `_estudio.position` (-5,-20), e outros possíveis transforms. O emissor deve seguir o pixel real da boca da caneca, não o dev.
- `Vitrine.mostrar` usa CHAO-244 como origem, por isso a cabeça do alto invade a faixa de nome. Resolver em Lote A: área de preview reservada, escala uniforme comum que caiba na maior aparência, nomes em controles separados. Alinhar raiz dos pés/patas ao piso central.
- `CatalogoNovoJogoV2.CABECA_PET` mistura x aproximado da cabeça e y do bounding box. Por exemplo, no Laranja quadro carinho 00, (56,39) não é pixel do topo da cabeça; o ponto está sobre fundo transparente. O ponto candidato medido sobre a testa/coroa é (67,46). Usar a tabela por quadro no manifesto v21b, espelhar x em 127-x com origem fixa.
- `Vitrine._aplicar_quadro_pose` coloca aquário estático pela PoseContatoNovoJogo e simultaneamente mantém `_compositor.visible=true`: risco de dois aquários. CompositorPet deve ser a única instância de sprite/nado, colocado no meio da ordem de camadas do corpo e mãos da pose. Nunca colar o sprite estático e deixar compositor visível.
- `PoseContatoNovoJogo._colar_cabeca`: PaperDoll.montar já desloca altura/respiração. Para aplicar junta do corpo, subtrair o dy incorporado. Usar a montagem da cabeça em altura média/respiração base só como composição de partes, **sem alterar dados da aparência**, ou compensar o dy matematicamente. Cabelo traseiro deve vir antes do corpo; demais camadas de cabeça depois. Preservar cabelo/barba/bigode/óculos.
- O compositor real possui um `AnimatedSprite2D` e `tocar` evita reiniciar quando está tocando; reiniciar fora da janela de carinho deve ser evitado. Um controlador de apresentação existente, sem novo relógio de jogo. Pausa/cancelamento/redução não alteram necessidades.

## Piloto calibrado

Novo corpo 176×256, pé (64,244), último pixel de sola na linha 244. A fonte de arte foi gerada a partir do PNG exato do alto musculoso com moletom vermelho; as seis bases são candidatas. Cabeça e cabelo/barba originais reutilizados. Testes de contato: mão Pug (140,192) com coroa Pug quadro 01 em (50,52): delta vertical 0; gato Laranja mão (136,186) com coroa (67,46) após espelhamento: delta vertical 0 no primeiro quadro. Na fase elevada a mão afasta-se intencionalmente. Contatos usam posição x do pet fixa durante o clipe calculada uma vez, mantendo y da âncora comum. Não reposicionar o corpo por frame. Nunca elevar o pet do chão para corrigir vertical. Não habilitar demais raças usando a mesma pose sem verificar cada clipe.
Aquário: suporte = média das duas mãos, manter âncora do recipiente nessa posição. Escala de prévia uniforme 0,82, **não redimensionar arquivo real**. Palms overlay recortado de pixels efetivamente visíveis da própria base; usar como camada foreground da pose. Sem máscara recolorível neste piloto.
O helper `implementacao/contato_palco_v21b.gd` é matemática de composição, não renderer. O laboratório mostra a composição das partes via API de imagem, usando PNGs reais do remoto e do piloto. Não copiar o projeto de demo para o jogo.

## Pós-aceite do piloto
Produzir as transições de aproximação/retorno e os quadros de contato nas alturas faltantes. Planejar lote por roupa e sexo, sempre validar físico/altura com fonte de referência. Para cada pose, manifesto deve ter geometria exata, neck/palma(s)/pé, estado de aprovação, hashes, temporização, camadas skin/roupa/calça com máscaras da convenção verde do PaperDoll. Cada combinação (72 × raças compatíveis) precisa comprovar contato antes de ativar. Expansão visual só após revisão do piloto; não criar 72 aproximações genéricas, não mover chão nem deformar sprite para disfarçar. O rosto original é frontal no piloto; eventual rotação real para olhar o pet exige arte própria, não inclinar o rosto atual. Preserve Pintada e recoloração original quando fallback.

## Verificação
180 checks pacote; 49 checks laboratório Godot 4.8, 0 falhas. Inclui caso Golden recusado para pose de Pug, espelhamento de pixel, junta alta compensada, âncoras, canvas e sola, emissor convertido, aquário fora do chão. A prova com PNG/GIF é uma composição isolada feita pelo Godot, não execução do fluxo do Novo Jogo. Na FiguraPersonagem do jogo, validar estados de pausa/cancelamento/redução, nomes e escalas de layout do Lote A. Último baseline remoto informado: 249; rodar a suíte real após sincronizar alterações. Nenhuma mecânica de pet.
