# Emprego e proposta

Depois da entrevista aprovada, a etapa vira `proposta`. A mensagem e o app Empregos mostram salário, contrato, escala e início. Apagar a mensagem não remove a proposta.

A proposta vence às 23:00 do terceiro dia, contando o recebimento. O início é o primeiro dia da escala depois do prazo. Aceitar mantém os outros processos abertos. Aceitar outra proposta encerra o emprego anterior na hora. Recusa ou expiração bloqueia a mesma vaga por 30 dias.

`s.emprego` guarda empresa, cargo, contrato, salário em centavos, escala, dias, início, chefe, stack e pagamentos previstos. As condições ficam congeladas na candidatura. O chefe é sorteado sem repetir o anterior e aplica um efeito inicial de estresse.

Pagamentos em meses que o calendário civil descreve na interface, sem alterar o dia absoluto do save. CLT: dia 15 (40%) e dia 30. PJ: dia 10 ou quinto dia útil, conforme o contrato. O primeiro mês é proporcional aos dias de vínculo. Plantão condicional não muda os dias regulares. O banco credita e preserva recebíveis na troca de emprego.

Confiança muda com atraso, falta, saída antecipada, daily e entregas. PIP e demissão estão em `Consequencias`: PIP abaixo de 20, recuperação em 35, demissão em 10, depois de review. Confiança não altera o salário contratado.

Não há negociação de proposta nesta versão.
