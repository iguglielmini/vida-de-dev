# Casa

Depois da introdução, que roda nela mesma, `scenes/casa/casa.tscn` é o hub. `Moradores` coloca o jogador e o pet. O pet anda pela quitinete, exceto peixe e quando reduzir movimento está ligado. Balão de pensamento e painel de decisão não existem nesta cena. Estão só no ADR 0011, PROPOSTO.

O rosto segue `Expressoes.do_jogador`. Eventos mapeados em `Expressoes.EVENTOS` tocam uma expressão por alguns segundos e depois voltam à base do estado. O relógio não remonta o paper doll se a base não mudou.

Dormir recupera energia. Dormir porque a energia acabou recupera menos (`Simulation.ENERGIA_SE_APAGOU` é 80, contra 100 ao acordar no horário). O fim do dia para o relógio.

A cena usa o candidato `CompositorMoradia` com a quitinete inicial. O rollback pintado é `assets/art/casa/quitinete_vazia.png`. `quitinete.png` e `quitinete_noite.png` continuam no disco e não são referenciados. A janela segue a região da partida quando há paisagem. Não há upgrade jogável de móvel, mudança de imóvel nem decoração. Os apps Imóveis e Casa estão desligados. Apartamento e casa existem só no laboratório.

O pet terrestre percorre `area_passeio` com posição lógica contínua. As caixas da mudança ficam no piso, à frente da geladeira, fora do vão da porta. Os potes da cena são só visuais: a casa continua sem estoque de comida e de água.

A iluminação segue o período do relógio: manhã, dia, tarde e noite. A HUD candidata mostra data, hora, velocidades, saldo, energia, humor e estresse. Pausar fica na HUD e abre o modal JOGO PAUSADO. Opções abre a mesma tela do menu, por cima do personagem, do pet e do HUD, e ao fechar devolve o modal. O rodapé fica com Celular e Dormir. Detalhe em [ADR 0024](../decisions/v1/0024-hud-e-controle-temporal.md) e [docs/art/moradias.md](../art/moradias.md).

A quitinete candidata V3B.1 deixa o personagem circular quando a aparência tem preset de caminhada. Clique no piso, rotina autônoma e chegada pela porta entram nesse candidato. A chegada espera o personagem no interior e o pet em `pe_pet` antes de fechar a porta. Sem pose compatível, a identidade permanece e o personagem não atravessa a porta. A mobília inicial candidata V1.2 troca só o desenho da cama e da estação. Não há pose nova de sentar, dormir ou programar na casa. Detalhe em [docs/art/caminhada.md](../art/caminhada.md) e [docs/art/moradias.md](../art/moradias.md).

## Planejado para a V1 (não implementado)

Apartamento e casa jogáveis e melhorias de mobília com efeito. Preços, compra e efeitos aguardam aprovação. Ver [ADR 0020](../decisions/v1/0020-vida-domestica-e-qualidade-visual.md).
