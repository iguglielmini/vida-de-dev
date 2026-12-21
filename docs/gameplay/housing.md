# Casa

Depois da mudança, `scenes/casa/casa.tscn` é o hub. `Moradores` coloca o jogador e o pet. O pet anda pela quitinete, exceto peixe e quando reduzir movimento está ligado. Balão de pensamento e painel de decisão não existem nesta cena. Estão só no ADR 0011, PROPOSTO.

O rosto segue `Expressoes.do_jogador`. Eventos mapeados em `Expressoes.EVENTOS` tocam uma expressão por alguns segundos e depois voltam à base do estado. O relógio não remonta o paper doll se a base não mudou.

Dormir recupera energia. Dormir porque a energia acabou recupera menos (`Simulation.ENERGIA_SE_APAGOU` é 80, contra 100 ao acordar no horário). O fim do dia para o relógio.

A cena usa o candidato `CompositorMoradia` com a quitinete inicial. O rollback pintado é `assets/art/casa/quitinete_vazia.png`. `quitinete.png` e `quitinete_noite.png` continuam no disco e não são referenciados. A janela segue a região da partida quando há paisagem. Não há upgrade jogável de móvel, mudança de imóvel nem decoração. Os apps Imóveis e Casa estão desligados. Apartamento e casa existem só no laboratório.

O pet terrestre percorre `area_passeio` com posição lógica contínua. As caixas da mudança ficam no piso, à frente da geladeira, fora do vão da porta. Os potes da cena são só visuais: a casa continua sem estoque de comida e de água.

A iluminação segue o período do relógio: manhã, dia, tarde e noite. Há pausa e o botão do celular, que vibra com notificação. Detalhe em [docs/art/moradias.md](../art/moradias.md).

O personagem da casa continua parado. O piloto de caminhada V3A está só no Character Lab, candidato a aceite visual. Detalhe em [docs/art/caminhada.md](../art/caminhada.md).
