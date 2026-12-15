extends "res://tests/caso_de_teste.gd"

func empregado(regra: String = "dia_10", inicio: int = 11) -> GameState:
	var s := GameState.new()
	s.emprego = {"candidatura": "a", "empresa": "Codeify", "inicio_dia": inicio,
		"salario": 270000, "pagamento": regra}
	Banco.atualizar(s)
	return s

func test_pj_2700_inicio_dia_11_explica_1800() -> void:
	var s := empregado()
	var f: Dictionary = s.folhas[0]
	igual(f["salario"], 270000)
	igual(f["inicio"], 11)
	igual(f["fim"], 30)
	igual(f["bruto"], 180000)
	igual(f["liquido"], 180000)
	igual(f["inss"], 0)
	igual(f["ir"], 0)
	igual(Banco.recebimentos(s)[0]["dia"], 40)
	s.dia = 31
	Banco.atualizar(s)
	igual(s.folhas[1]["bruto"], 270000, "mês completo mantém salário contratado")

func test_pagamento_manual_insuficiente_e_idempotente() -> void:
	var s := empregado()
	s.saldo = 0
	verdadeiro(Banco.pagar_conta(s, "aluguel:30").is_empty())
	s.dia = 31
	Banco.atualizar(s)
	igual(s.saldo, 0, "conta vencida não debita")
	s.saldo = 100000
	verdadeiro(not Banco.pagar_conta(s, "aluguel:30").is_empty())
	igual(s.saldo, 35000)
	verdadeiro(Banco.pagar_conta(s, "aluguel:30").is_empty())
	igual(s.saldo, 35000)

func test_deposito_pj_persistido_nao_duplica() -> void:
	var s := empregado()
	s.dia = 40
	Banco.atualizar(s)
	igual(s.saldo, 330000)
	var salvo := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	Banco.atualizar(salvo)
	igual(salvo.saldo, 330000)
	igual(salvo.folhas[0]["pago_saldo"], 180000)

func test_clt_adiantamento_e_saldo() -> void:
	var s := empregado("clt", 1)
	s.dia = 15
	Banco.atualizar(s)
	igual(s.saldo, 258000)
	s.dia = 30
	Banco.atualizar(s)
	igual(s.saldo, 150000 + Finance.clt_liquido(270000))
	verdadeiro(Banco.recebimentos(s).is_empty())

func test_pj_quinto_util_e_troca_preserva_recebivel() -> void:
	var s := empregado("quinto_util", 1)
	s.dia = 10
	Banco.encerrar_emprego(s)
	s.emprego = {}
	igual(s.folhas[0]["bruto"], 90000)
	igual(Banco.recebimentos(s)[0]["dia"], 37)
	s.dia = 37
	Banco.atualizar(s)
	igual(s.saldo, 240000)

func test_migracao_v6_preserva_saldo_sem_credito_retroativo() -> void:
	var s := GameState.from_dict({"schema_version": 6, "dia": 40, "saldo": 123456,
		"emprego": {"salario": 270000, "inicio_dia": 11, "pagamento": "dia_10"}})
	igual(s.saldo, 123456)
	igual(s.emprego["banco_inicio"], 41)
	Banco.atualizar(s)
	igual(s.saldo, 123456)
