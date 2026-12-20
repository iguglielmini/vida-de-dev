# Casa

Depois da mudança, `scenes/casa/casa.tscn` é o hub. `Moradores` coloca o jogador e o pet. O pet anda pela quitinete, exceto peixe e quando reduzir movimento está ligado. Balão de pensamento e painel de decisão não existem nesta cena. Estão só no ADR 0011, PROPOSTO.

O rosto segue `Expressoes.do_jogador`. Eventos mapeados em `Expressoes.EVENTOS` tocam uma expressão por alguns segundos e depois voltam à base do estado. O relógio não remonta o paper doll se a base não mudou.

Dormir recupera energia. Dormir porque a energia acabou recupera menos (`Simulation.ENERGIA_SE_APAGOU` é 80, contra 100 ao acordar no horário). O fim do dia para o relógio.

A cena usa `assets/art/casa/quitinete_vazia.png`. `quitinete.png` e `quitinete_noite.png` continuam no disco e não são referenciados. Não há upgrade de móvel, mudança de imóvel nem decoração. Os apps Imóveis e Casa estão desligados.

À noite a casa escurece. Há pausa e o botão do celular, que vibra com notificação.
