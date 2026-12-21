# Personagem V3A — contrato do piloto de caminhada

Status: CANDIDATA A ACEITE VISUAL. Integrado no Character Lab; 0 geometrias aprovadas. A casa jogável não usa esta caminhada. A matriz de 72 geometrias é a mesma do paper doll, mas apenas duas aparências exatas possuem piloto. A aparência é condição cumulativa, inclusive ausência de acessórios e Pintada. Não substituir um físico, altura, sexo ou cabelo por outro.

## Arte
Canvas RGBA 128×256 e âncora nominal de pés (64,244), com pixel mais baixo em y244; Nearest, sem mipmap. Cada ciclo possui 4 quadros de 210ms (velocidade inicial 180px/s horizontal e 64px/s vertical). O espelho lateral foi compensado em 1 px para manter o eixo 64. Parte da alternância frontal/traseira usa espelho do corpo para assegurar pernas opostas. Os 6 arquivos legados fornecidos somente em demo/dependencias foram conferidos com blobs da branch feat/layout-melhorias (manifesto contém hashes). Frente composta: corpo vestido sem cabeça a partir de y70, cabeça legada, cabelo frontal legado, ordem Over. As outras direções não são paper dolls completos. Não confundir sprite completo com componente modular.

## Integração atual
O piloto está no Character Lab. `CatalogoCaminhadaV3A` resolve as duas aparências. `FiguraPersonagem` desenha. O deslocamento reusa `MotorRotaPetV2`. O descanso parado continua no Paper Doll aprovado. A posição lógica é o pé em float; a fase segue a distância percorrida. Reduzir movimento congela a passada sem impedir o deslocamento do laboratório. Pausa congela fase e coordenadas. O laboratório isolado do ZIP não virou arquitetura do jogo. A casa jogável não anda. Percurso com mobília, HUD, animais, oclusão e ordenação pelo pé continua pendente. Recoloração e acessórios só com arte aprovada.

## Próximas fases propostas
1. Aprovar o piloto visual de caminhada e corrigir perfil/repouso direcional.
2. Ampliar para 72 geometrias e modularizar acessórios/cabelos/cores nas quatro direções.
3. Relacionar ações às âncoras da casa: porta, chegada, andar até móvel, sentar, programar (reutilizar Posto V2), beber café, dormir, abrir geladeira e interação com pets.
4. Só após revisão: habilitar nas moradias, com roteamento real, janelas e ciclo de tempo existentes, sem duplicar relógios e sem novas regras econômicas.
