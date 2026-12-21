# Entrevista

Cena `scenes/entrevista/entrevista.tscn`. O recrutador sai de `Catalogo.RECRUTADORES` e não se repete como um único NPC fixo.

Impressão inicial 50, mais 5 se a origem é faculdade, menos 10 se remarcou. Nervoso inicial 25, ou 50 se a energia está abaixo de 30, mais o efeito do entrevistador. Nervoso a partir de 80 tira 10 no fim. Mínimos: júnior 55, pleno 65, sênior 75.

A chamada mostra o recrutador e o jogador com `FiguraPersonagem`. Só quem está na linha digitada mexe a boca. O outro pisca e mantém a própria expressão. Com reduzir movimento, a legenda aparece inteira e a boca não fica aberta.

Resposta positiva deixa os dois felizes. Resposta negativa deixa o recrutador irritado e o jogador confuso. Aprovação: os dois felizes. Reprovação: recrutador entediado e jogador desesperado. Esses rostos vêm de `Expressoes`, não de um atributo novo.

Não existe uma cena separada de atendimento a cliente. O papel `cliente` existe nos ids de aparência, sem diálogo próprio.

O convite, o horário e o prazo do link estão em [recruitment.md](recruitment.md).

Planejado para a V1, não implementado: atributos e ajuste de origem na impressão, conforme [ADR 0017](../decisions/v1/0017-recrutamento-entrevista-e-estagio.md).
