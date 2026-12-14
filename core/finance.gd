class_name Finance
extends RefCounted
## Regras de dinheiro. Tudo em centavos.

## Tabela progressiva do INSS 2026: [teto da faixa em centavos, alíquota].
const FAIXAS_INSS := [
	[162100, 0.075],
	[290284, 0.09],
	[435427, 0.12],
	[847555, 0.14],
]
const ISENCAO_IR := 500000 # salários até R$ 5.000,00 não pagam IR
const ADIANTAMENTO_CLT := 0.4
const DESCONTO_SIMPLIFICADO := 60720
## Tabela mensal 2026, sem dependentes: [limite, alíquota, parcela a deduzir].
## Fonte: https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/tabelas/2026
const FAIXAS_IR := [[242880, 0.0, 0], [282665, 0.075, 18216],
	[375105, 0.15, 39416], [466468, 0.225, 67549], [9223372036854775807, 0.275, 90873]]


static func inss(bruto: int) -> int:
	var total := 0.0
	var anterior := 0
	for faixa in FAIXAS_INSS:
		if bruto <= anterior:
			break
		var limite: int = faixa[0]
		total += (mini(bruto, limite) - anterior) * float(faixa[1])
		anterior = limite
	return roundi(total)


## Usa a dedução mais favorável entre INSS e desconto simplificado; redução de 2026.
static func ir(bruto: int) -> int:
	if bruto <= ISENCAO_IR:
		return 0
	var base := maxi(0, bruto - maxi(inss(bruto), DESCONTO_SIMPLIFICADO))
	for faixa in FAIXAS_IR:
		if base <= int(faixa[0]):
			var imposto := maxi(0, roundi(base * float(faixa[1])) - int(faixa[2]))
			var reducao := maxi(0, roundi(97862 - 0.133145 * bruto)) if bruto <= 735000 else 0
			return maxi(0, imposto - reducao)
	return 0


static func clt_liquido(bruto: int) -> int:
	return bruto - inss(bruto) - ir(bruto)


## Pagamentos de um mês CLT. Com adiantamento: 40% do bruto no dia 15 e o resto no dia 30.
static func clt_pagamentos(bruto: int, com_adiantamento: bool) -> Array[Dictionary]:
	var liquido := clt_liquido(bruto)
	var pagamentos: Array[Dictionary] = []
	if com_adiantamento:
		var adiantamento := roundi(bruto * ADIANTAMENTO_CLT)
		pagamentos.append({"dia": 15, "valor": adiantamento})
		pagamentos.append({"dia": 30, "valor": liquido - adiantamento})
	else:
		pagamentos.append({"dia": 30, "valor": liquido})
	return pagamentos


## 123456 vira "R$ 1.234,56".
static func formatar_reais(centavos: int) -> String:
	return formatar_moeda(centavos, "R$")


## Valor com a moeda da região, no formato brasileiro: "US$ 1.234,56".
@warning_ignore("integer_division")
static func formatar_moeda(centavos: int, simbolo: String) -> String:
	var negativo := centavos < 0
	var v := absi(centavos)
	var inteiro := str(v / 100)
	var milhares := ""
	while inteiro.length() > 3:
		milhares = "." + inteiro.substr(inteiro.length() - 3) + milhares
		inteiro = inteiro.substr(0, inteiro.length() - 3)
	return "%s%s %s%s,%02d" % ["-" if negativo else "", simbolo, inteiro, milhares, v % 100]


## Versão curta, sem centavos quando é valor redondo: "R$ 650".
static func formatar_curto(centavos: int, simbolo: String) -> String:
	var completo := formatar_moeda(centavos, simbolo)
	return completo.trim_suffix(",00")
