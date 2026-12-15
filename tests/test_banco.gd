extends "res://tests/caso_de_teste.gd"

func empregado(regra: String = "dia_10", inicio: int = 11) -> GameState:
	var s := GameState.new()
	s.emprego = {"candidatura": "a", "empresa": "Codeify", "inicio_dia": inicio,
		"salario": 270000, "pagamento": regra}
	Banco.atualizar(s)
	return s

func test_pj_2700_inicio_dia_11_proporcional_civil() -> void:
	var s := empregado()
	var f: Dictionary = s.folhas[0]
	igual(f["salario"], 270000)
	igual(f["inicio"], 11)
	igual(f["fim"], 31)
	igual(f["bruto"], 182903)
	igual(f["liquido"], 182903)
	igual(f["inss"], 0)
	igual(f["ir"], 0)
	igual(Banco.recebimentos(s)[0]["dia"], 41)
	s.dia = 32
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
	s.dia = 41
	Banco.atualizar(s)
	igual(s.saldo, 332903)
	var salvo := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	Banco.atualizar(salvo)
	igual(salvo.saldo, 332903)
	igual(salvo.folhas[0]["pago_saldo"], 182903)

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
	igual(s.folhas[0]["bruto"], 87097)
	igual(Banco.recebimentos(s)[0]["dia"], 38)
	s.dia = 38
	Banco.atualizar(s)
	igual(s.saldo, 237097)

func test_migracao_v6_preserva_saldo_sem_credito_retroativo() -> void:
	var s := GameState.from_dict({"schema_version": 6, "dia": 40, "saldo": 123456,
		"emprego": {"salario": 270000, "inicio_dia": 11, "pagamento": "dia_10"}})
	igual(s.saldo, 123456)
	igual(s.emprego["banco_inicio"], 41)
	Banco.atualizar(s)
	igual(s.saldo, 123456)

func test_relogio_recupera_deposito_vencido_sem_dormir_ou_duplicar() -> void:
	var s := empregado()
	s.dia = int(s.folhas[0]["dia_saldo"])
	var saldo := s.saldo
	var valor := int(s.folhas[0]["liquido"])
	verdadeiro(Simulation.avancar_tempo(s, 1).has("salario_recebido"))
	igual(s.saldo, saldo + valor)
	verdadeiro(not Simulation.avancar_tempo(s, 1).has("salario_recebido"))
	igual(s.saldo, saldo + valor)
