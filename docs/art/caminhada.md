# Caminhada do personagem

Candidata a aceite visual. A casa jogável anda para as aparências com preset exato. O Character Lab continua disponível.

## O que está integrado

`CatalogoCaminhadaV3A` resolve o piloto. `FiguraPersonagem.definir_caminhada` mostra a pose. O laboratório desloca o pé com `MotorRotaPetV2`. Não há segundo compositor, relógio, save nem motor de produção.

`CatalogoCaminhada` tenta o V3A e depois o V3B.1. Presets exatos:

- `m_medio_medio_camiseta_curto`
- `f_medio_medio_camiseta_curto`
- `m_medio_medio_camiseta_curto_barba_longa_oculos_pintada`

A condição é cumulativa. Fora disso a figura frontal permanece e a limitação é registrada. A casa e o laboratório não trocam a aparência por outro preset. O V3B.1 não recolore os quadros novos.

Canvas 128×256. Pés em (64, 244). Filtro Nearest. Escala 1.

Frente: corpo vestido do piloto, cabeça aprovada e cabelo curto aprovado. Costas, direita e esquerda: sprites candidatos completos. A esquerda é o espelho da direita, com compensação de 1 px. Ao parar, volta o Paper Doll frontal. O PNG `repouso_frontal.png` do pacote fica no disco e não substitui o descanso aprovado.

A posição lógica do pé é ponto flutuante. Só o desenho arredonda. A fase da passada segue a distância percorrida, não o FPS. Velocidade inicial de demonstração: 180 px/s na lateral e 64 px/s na vertical. Cadência inicial: 210 ms por quadro. Esses números esperam revisão visual.

Parado não anima caminhada. Chegada interrompe a pose. Pausa congela coordenada e fase. Reduzir movimento congela o quadro 0 e ainda permite o deslocamento no laboratório.

## Character Lab

O modo Caminhada abre a quitinete candidata com `CompositorMoradia`. Controles: V3A M, V3A F, quatro direções, pausa, reiniciar, reduzir movimento e âncoras. Clique no piso também desloca. A faixa do laboratório ainda atravessa mobília.

## Casa jogável

Com `Settings.caminhada_casa`, a quitinete chama `definir_caminhada`. Clique ou toque no piso desloca o personagem. A rotina autônoma anda até janela, mesa, cama, geladeira e área livre, observa e descansa. Atividade sem pose termina em repouso. A chegada depois do Novo Jogo abre a porta, faz o personagem entrar e, se houver cão ou gato, o pet segue até `pe_pet`. A chegada só fecha a porta depois que os dois saem do vão. Voltar do celular ou carregar partida não repete a chegada. Aparência sem preset ou com altura alta não atravessa a porta.

## Evolução prevista, sem implementação

A casa pode crescer em cima dos mesmos componentes:

1. Porta: âncora de aproximação, pose de abrir e fechar, vão só depois do quadro aberto.
2. Entrada com pet: o dev cruza o vão; o pet terrestre segue `CompositorPet` e `MotorRotaPetV2`. Sem pet, ninguém instancia o animal. Peixe só com pose compatível.
3. Andar até o móvel: destino na âncora de interação, não no centro do sprite.
4. Sentar e programar: ao chegar, reutilizar `PostoTrabalho` e `PostoV1`. A pose frontal de programar continua reprovada.
5. Café: âncora da caneca, pose de preparar e beber, fumaça na origem do objeto.
6. Geladeira: âncora de porta, abrir, pegar, fechar. Sem inventário novo neste desenho.
7. Comer: só depois de regra de estoque. A casa ainda não autoriza consumo autônomo.
8. Deitar e dormir: âncora da cama, pose de deitar, `Simulation` continua dona do sono.
9. Carinho: o cuidado atual de Saúde permanece. Pose nova só com arte aprovada.
10. Circulação autônoma: o relógio do jogo decide; a cena só desloca. Sem segundo relógio.

Mais tarde entram obstáculos, colisão, profundidade pelo pé, oclusão da mobília e âncoras de interação. A faixa atual do laboratório não resolve isso.

As outras 70 geometrias, recoloração, cabelos e acessórios esperam produção. Perfil e costas ainda não são Paper Doll modular.

Contrato do pacote: [production/personagem-v3a-caminhada.md](production/personagem-v3a-caminhada.md).
