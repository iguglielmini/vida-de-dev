extends "res://tests/caso_de_teste.gd"


func test_inss_progressivo() -> void:
	igual(Finance.inss(100000), 7500, "R$ 1.000")
	igual(Finance.inss(320000), 27260, "R$ 3.200, valor da tela Contratado")


func test_inss_respeita_o_teto() -> void:
	igual(Finance.inss(2000000), Finance.inss(847555))
	igual(Finance.inss(847555), 98809)


func test_liquido_clt() -> void:
	igual(Finance.clt_liquido(320000), 292740)


func test_pagamentos_clt() -> void:
	var com := Finance.clt_pagamentos(320000, true)
	igual(com.size(), 2)
	igual(com[0], {"dia": 15, "valor": 128000})
	igual(com[1], {"dia": 30, "valor": 164740})
	var sem := Finance.clt_pagamentos(320000, false)
	igual(sem, [{"dia": 30, "valor": 292740}])


func test_formatar_reais() -> void:
	igual(Finance.formatar_reais(65000), "R$ 650,00")
	igual(Finance.formatar_reais(123456), "R$ 1.234,56")
	igual(Finance.formatar_reais(123456789), "R$ 1.234.567,89")
	igual(Finance.formatar_reais(-1005), "-R$ 10,05")


func test_formatar_outras_moedas() -> void:
	igual(Finance.formatar_moeda(150000, "US$"), "US$ 1.500,00")
	igual(Finance.formatar_curto(65000, "R$"), "R$ 650")
	igual(Finance.formatar_curto(65050, "€"), "€ 650,50")
