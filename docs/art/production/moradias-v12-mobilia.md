# Vida de Dev — Moradias V1.2 / revisão de mobília

**Proposta artística aprovada para produção; sprites e composição candidatos a aceite visual no jogo.**

Corrige o desenho frontal vertical da cama e o notebook/mesa aparentemente flutuantes. A cama agora é horizontal, com colchão xadrez e base simples de madeira. A estação fica em 3/4, com cadeira lateralizada, notebook e caneca apoiados no tampo. Os cinco PNG RGBA são independentes, com alpha binário para Nearest.

## Conteúdo

- `assets/art/moradias/v1/objetos_revisao_v12/`: cinco PNGs e manifesto.
- `referencia/moradias/v12/`: conceito aprovado, atlas fonte, quatro renderizações da prova no Godot e relatórios.
- `demo/moradias_v12/`: projeto isolado e dependências antigas, exclusivamente para reproduzir a prévia. Não substituir o projeto principal.
- `tools/validar_moradias_v12.py`: valida hashes, transparência, dimensões, âncoras, contatos com piso e tampo.
- `PROMPT-GROK.md`: integração no checkout local.

## Compatibilidade

Apenas a mobília inicial da quitinete, preservando os IDs do catálogo:
- cama/01_colchao → cama de solteiro horizontal de baixo custo, base de madeira (sem alteração de compra ou tier);
- mesa/01_simples;
- cadeira/01_madeira;
- computador/01_notebook;
- decoracao/caneca.

As versões de móveis superiores, apartamento e casa permanecem no V1. Não sobrescrever PNGs legados ou mudar save/economia. Não há nova animação de sentar, dormir ou programar; as âncoras são propostas para produção futura. A orientação diagonal exige prova de encaixe com o Posto V2 em uso, sem alterar suas seis peças aprovadas nem forçar uma pose de costas incompatível. Mantém-se a composição atual de trabalho até existir transição de contato validada.

## Contrato de coordenadas

O manifesto usa canvas fonte 1024×474 e destino 844×390. A posição de cada sprite é topo esquerdo, a âncora é local em pixels. Converter uma única vez via transformação uniforme da cena real, sem distorção; a prova usa resize Nearest do cenário. Os pontos de pé e âncoras da mesa foram validados sobre os pixels de cada prop. As sombras são procedurais e ficam no piso. O notebook e a caneca são filhos do tampo e acompanham o deslocamento da mesa; a cadeira é independente. A cadeira e a mesa podem compartilhar parte das pegadas intencionalmente: usar união na navegação. O potes V1 são reaproveitados, alinhados lado a lado.

## Executar

Na raiz extraída:
```sh
python3 tools/validar_moradias_v12.py
godot --headless --path demo/moradias_v12 -s renderizar.gd
```

Resultados desta entrega: 97 verificações Python, 93 verificações Godot, 0 falhas. A prova foi renderizada por Godot Image, não é captura da janela da versão local do jogo. A estrutura, janela, personagem, cozinha, caixas, potes e porta antigos da demonstração não devem ser importados nem substituídos. A porta de referência V1 da prévia não representa a V3B.2 corrigida pelo proprietário; não há HUD na prova. Não testamos a casa jogável/rotas/oclusão real; revalidar no checkout atual e capturar telas. Não há commit ou push.

## Integração no checkout

Candidata. `CatalogoMoradiasV1` resolve os cinco IDs iniciais da quitinete para `objetos_revisao_v12/`. `CompositorMoradia` desenha os sprites, as sombras de contato e ordena pelo pé. Notebook e caneca usam os slots locais da mesa. A navegação usa as pegadas novas e 8 amostras por pixel no trecho livre. A chegada espera o personagem no interior e o pet em `pe_pet`. Porta V3B.1, HUD, janela regional, potes e caixas permanecem. Upgrade, apartamento e casa continuam no V1. Capturas da casa jogável em `_arquivo_local/relatorios_validacao/moradias_v12/`. A partida real do menu até a quitinete está em `_arquivo_local/relatorios_validacao/moradias_v12/qa/`. O aceite visual ainda não foi registrado.
