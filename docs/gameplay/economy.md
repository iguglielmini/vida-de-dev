# Economia

Dinheiro em centavos. A interface usa `Finance.formatar_moeda` e `formatar_curto`.

INSS e líquido CLT estão em `core/finance.gd`, com tabela usada pelo jogo para 2026. O adiantamento CLT é 40% no dia 15. O restante fecha no dia 30.

Aluguel a cada 30 dias. O valor inicial do script é 65000 centavos e a região troca esse número na partida nova.

Contas só são pagas à mão, com confirmação e saldo suficiente. Inadimplência avisa e, depois do prazo em `Consequencias` (`DIAS_AVISO_CONTA` 7, `DIAS_FALENCIA_CONTA` 15), pode encerrar em falência.

O app Banco mostra extrato, contas e demonstrativo. O demonstrativo de PJ ainda falha no teste de interface `verificar_regressoes.gd` na checagem "data PJ usa dia do mês". A regra de calendário em `core/` tem testes próprios que passam. A falha é de apresentação nessa verificação, não uma licença para mudar a folha sem uma tarefa específica.

Não há freela jogável. A menção a pagamento de freela no desenho antigo do calendário não cria contratos de freela.
