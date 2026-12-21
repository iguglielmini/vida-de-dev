# Economia

Dinheiro em centavos. A interface usa `Finance.formatar_moeda` e `formatar_curto`.

INSS e líquido CLT estão em `core/finance.gd`, com tabela usada pelo jogo para 2026. O adiantamento CLT é 40% no dia 15. O restante fecha no dia 30.

Aluguel a cada 30 dias. O valor inicial do script é 65000 centavos e a região troca esse número na partida nova.

Contas só são pagas à mão, com confirmação e saldo suficiente. Inadimplência avisa e, depois do prazo em `Consequencias` (`DIAS_AVISO_CONTA` 7, `DIAS_FALENCIA_CONTA` 15), pode encerrar em falência.

O app Banco mostra extrato, contas e demonstrativo. O recebimento PJ usa a data civil, por exemplo `10 Fevereiro 2024`. A regra de calendário em `core/` e a verificação de interface conferem o dia 10 do mês.

Não há freela jogável. A menção a pagamento de freela no desenho antigo do calendário não cria contratos de freela.

## Planejado para a V1 (não implementado)

Financiamento da Faculdade de R$ 1.000 × 60 (R$ 60.000), só para partidas novas. Hoje o código usa 30.000 centavos × 24, escalado por região. Ver [ADR 0016](../decisions/v1/0016-financiamento-e-economia.md).
