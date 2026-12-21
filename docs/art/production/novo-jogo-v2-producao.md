# Contrato de arte — Novo Jogo V2

Estado: layout aprovado; assets novos candidatos. Alvo: Godot 4.8, GDScript, mobile landscape, base 844×390, Nearest, fontes existentes VT323 e Press Start 2P.

## Identidade e direção visual

Usar os dez mockups como referência de layout e qualidade, nunca como imagem única com botões falsos. Recriar controles nativos: progressão, foco, seleção, navegação, textos, previews, campos obrigatórios e feedback. Fundo estrelado roxo/azul, painéis escuros com borda pixel art azul, creme e dourado, iluminação quente no palco, sombra coerente, realce legível. Sem padrão xadrez de transparência visível no runtime. Sem mudar a escala-base, as fontes ou a identidade dos sprites aprovados. Não usar imagem esticada para botões; recursos de nove segmentos com margens declaradas.

## Manifesto

Caminho: `assets/art/ui/novo_jogo_v2/manifesto.json`. Todas as entradas relativas referem-se a esse diretório. O manifesto é fonte de mapeamento de arte, não de regras do jogo. `files` contém dimensões e SHA-256 de cada PNG. Não modificar os PNGs existentes. Em `ui`, as margens de ninepatch/content_margin estão em ordem esquerda, topo, direita, base. Usar StyleBoxTexture e margens especificadas, foco visível próprio, estilo normal, pressionado, hover, selecionado, desabilitado e erro.

| Grupo | Conteúdo / direção |
|---|---|
| Cenários | fundo noturno; estúdio 310×341, piso (155,245), emissor de café (83,144), brilho (279,120) |
| UI | 9 estados gráficos reutilizáveis: painel, normal, selecionado, etapa concluída, pendente, desabilitado, campo, erro e cartão |
| Origens | faculdade, bootcamp, autodidata; vantagens e desvantagens do catálogo real |
| Regiões | 12 estados/DF como na referência, 4 ilustrações genéricas de regiões internacionais/contingência |
| Ícones | 24 imagens de habilidades, cuidados e necessidades; sem lógica associada |
| Props | cenário sem pet e ilustração complementar de cuidados de peixe |
| Efeitos | quatro quadros de fumaça (loop), coração (one-shot), brilho (loop), de acordo com manifesto e recursos .tres |

## Cobertura de contato dev–pet
- 20 bases, 60 máscaras candidatas e 4 sobreposições de palma para aquário.
- Geometrias explícitas: `m_medio_media_camiseta` e `f_medio_media_camiseta` (somente modo Pintada no candidato). O resolvedor deve mapear a nomenclatura local real; não renomear IDs do save.
- Canvas 176×256, pé (64,244): encaixar na âncora de pé já usada no canvas frontal 128×256. Não alterar a posição da raiz ao trocar quadro. Cada quadro traz pescoço e mão candidatos. Ancorar cabeça e cabelos no pescoço; manter o empilhamento real de cabelo traseiro, corpo, rosto, cabelo frontal e acessórios. Aplicar a diferença de âncoras ao conjunto de cabeça, nunca escalar ou deformar o rosto. Validar cabelo longo/cacheado e acessórios em Godot antes de habilitar. Se qualquer componente ficar incompatível, retornar à composição frontal original.
- Cães altos, médios e baixos: 5 passos por clipe (aproximar, repouso de carinho A, B, A, retornar), 240/320/220/320/240 ms, duração 1340 ms; os quadros são desenhados, não interpolação.
- Gatos: selecionar clipe médio/baixo de acordo com contato validado individualmente; respeitar espelhamento, contato e chão (o lab tem âncoras candidatas e não é prova de alinhamento final).
- Peixe: dois quadros segurando aquário, 1400/1000 ms. Aquário existente em movimento, palma por cima da borda; nunca desenhar um segundo peixe. Pet no jogo ID `peixe`, arte `peixinho`. Utilizar sprite original do aquário com âncora (64,104).
- O pet usa canvas 128×112, âncora (64,104), mantendo as proporções dos pacotes anteriores. reutilizar `CompositorPet`, catálogo e SpriteFrames existentes. Sem desenhos substitutos para as nove raças.
- As máscaras novas são extrações heurísticas para inspeção do artista; não habilitar recoloração da pose sem aprovação, incluindo pele, camiseta e calça. Modos incompatíveis ficam em postura frontal normal. A pose de contato não é um preset alternativo do personagem.
- Uma ação de visualização por vez. No trocar pet, trocar aparência ou sair da etapa, cancelar a anterior e recompor com as escolhas atuais. Ao tocar o palco, repetir ação sem afetar recursos, necessidades, relógio de jogo ou humor. Reduzir movimento: mostrar pose estável compatível, sem efeitos animados; pausa congela. Fora da etapa, não executar loops inúteis. Sem áudio novo.

## Navegação e validação

Etapas e abas conforme mockups aprovados: Personagem (Corpo, Rosto, Roupa); Pet (Sem pet, Peixe, Gato, Cachorro); Origem; Região; Confirmar. Nome do dev obrigatório após remoção de espaços externos. Nome do pet obrigatório somente se houver pet. Placeholder não é valor. Bloquear avanço e início por qualquer caminho (toque, teclado, controle, clique, navegação direta), exibir erro contextual, marcar a etapa pendente e focar o campo correto; na confirmação revalidar tudo. Permitir acentos, respeitar limites existentes. Retorno conserva customização e nomes válidos, seleção Sem pet elimina exigência do nome e não instancia pet. Sem escrita de save antes da confirmação normal.

Bônus/ônus são tema de RPG satírico e parte da apresentação visual, não alteração do balanceamento. Ler ADR e IDs de habilidade existentes; se não houver decisão, exibir claramente como previsão/proposta em revisão no lab, não atribuir pontos à criação nem prometer vantagem ativa no jogo. Sem alterações de necessidades, economia, passeio, comida, sede ou balões de pensamento nesta entrega. Ícones ficam prontos para o futuro ADR.

## Aceite

Comparar os dez mockups com capturas reais. Validar cada altura, corpo, sexo, cabelo, acessórios e recoloração normal, inclusive as 70 geometrias sem contato novo. Validar os nove pets e Sem pet. Gravar GIFs reais das interações com cães, gatos e peixe; checar patinhas, pés, cabeça, mãos, recipiente, sombras, transições e clipping. Não dar aceite por teste estrutural. O usuário aprova a revisão visual.
