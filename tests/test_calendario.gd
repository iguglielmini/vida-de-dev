extends "res://tests/caso_de_teste.gd"

func test_meses_bissextos_e_virada_do_ano() -> void:
	igual(Calendario.data(32), {"dia": 1, "mes": 2, "ano": 2024})
	igual(Calendario.data(60), {"dia": 29, "mes": 2, "ano": 2024})
	igual(Calendario.data(61), {"dia": 1, "mes": 3, "ano": 2024})
	igual(Calendario.formatar(366), "31 Dezembro 2024")
	igual(Calendario.formatar(367), "01 Janeiro 2025")
	igual(Calendario.dias_no_mes(2025, 2), 28)
	igual(Calendario.dias_no_mes(2100, 2), 28)
	igual(Calendario.dias_no_mes(2400, 2), 29)
	for dia in range(1, 1500):
		var d := Calendario.data(dia)
		igual(Calendario.absoluto(d["ano"], d["mes"], d["dia"]), dia)

func test_todas_regioes_tem_pais_e_feriados() -> void:
	for grupo in Catalogo.ORDEM_REGIOES:
		for lugar in Catalogo.REGIOES[grupo]["lugares"]:
			var pais := Feriados.pais_da_regiao(grupo, lugar["nome"])
			verdadeiro(not pais.is_empty(), lugar["nome"])
			verdadeiro(Feriados.nome(Calendario.absoluto(2024, 12, 25), pais).contains("Natal"))

func test_feriados_moveis_e_nacionais_sem_ponto_facultativo() -> void:
	igual(Feriados.pascoa(2024), Calendario.absoluto(2024, 3, 31))
	igual(Feriados.pascoa(2025), Calendario.absoluto(2025, 4, 20))
	igual(Feriados.nome(Calendario.absoluto(2024, 3, 29), "Brasil"), "Sexta-feira Santa")
	igual(Feriados.nome(Calendario.absoluto(2024, 2, 13), "Brasil"), "")
	verdadeiro(not Feriados.nome(Calendario.absoluto(2024, 2, 13), "Argentina").is_empty())
	verdadeiro(not Feriados.nome(Calendario.absoluto(2024, 11, 20), "Brasil").is_empty())
	igual(Feriados.nome(Calendario.absoluto(2024, 12, 24), "Polônia"), "")
	verdadeiro(not Feriados.nome(Calendario.absoluto(2025, 12, 24), "Polônia").is_empty())
	igual(Feriados.nome(Calendario.absoluto(2024, 3, 29), "Irlanda"), "")

func test_transferencias_nacionais_e_solsticio() -> void:
	verdadeiro(Feriados.nome(Calendario.absoluto(2027, 12, 24), "EUA").contains("observado"))
	igual(Feriados.nome(Calendario.absoluto(2024, 1, 8), "Colômbia"), "Reis Magos")
	igual(Feriados.nome(Calendario.absoluto(2024, 2, 5), "México"), "Constituição")
	igual(Feriados.nome(Calendario.absoluto(2025, 4, 26), "Holanda"), "Dia do Rei")
	igual(Feriados.nome(Calendario.absoluto(2030, 2, 1), "Irlanda"), "Santa Brígida")
	igual(Feriados.nome(Calendario.absoluto(2024, 6, 20), "Chile"), "Povos Indígenas")
	igual(Feriados.nome(Calendario.absoluto(2026, 6, 21), "Chile"), "Povos Indígenas")

func test_feriado_sem_daily_falta_ou_consumo_de_sprint() -> void:
	var s := GameState.new()
	s.emprego = {"candidatura": "a", "inicio_dia": 1, "contrato": "CLT remoto"}
	s.dia = Calendario.absoluto(2024, 5, 1)
	s.minuto = 600
	Trabalho.preparar(s)
	verdadeiro(not Trabalho.dia_util(s))
	verdadeiro(not Trabalho.atualizar(s).has("daily_convocada"))
	verdadeiro(Trabalho.agir(s, "iniciar").is_empty())
	verdadeiro(AgendaTrabalho.descricao(s).contains("Dia do Trabalho"))
	Simulation.dormir(s)
	igual(s.trabalho["confianca"], 60)
	igual(s.trabalho["sprint"]["decorridos"], 0)
	verdadeiro(Trabalho.dia_util(s))

func test_quinto_util_pula_feriado_pais_e_consiste_com_folha() -> void:
	var s := GameState.new()
	s.regiao_grupo = "europa"
	s.regiao_lugar = "Irlanda"
	s.emprego = {"candidatura": "a", "salario": 270000, "inicio_dia": 1, "pagamento": "quinto_util", "pais": "Irlanda"}
	Banco.atualizar(s)
	var esperado := Calendario.absoluto(2024, 2, 8) # 5/fev: Santa Brígida.
	igual(Banco.recebimentos(s)[0]["dia"], esperado)
	igual(Contratacao.proximos_pagamentos(s.emprego, 1)[0]["dia"], esperado)
	igual(Banco._dia_pj(1, "quinto_util", "Brasil"), Calendario.absoluto(2024, 2, 7))
	s.dia = esperado - 1
	Banco.atualizar(s)
	igual(s.saldo, 150000)
	s.dia = esperado
	verdadeiro(Banco.atualizar(s).has("salario_recebido"))
	igual(s.saldo, 420000)
	verdadeiro(not Banco.atualizar(s).has("salario_recebido"))

func test_fevereiro_mes_completo_nao_reduz_salario() -> void:
	for ano in [2024, 2025]:
		var s := GameState.new()
		s.dia = Calendario.absoluto(ano, 2, 1)
		s.emprego = {"candidatura": "b", "salario": 270000, "inicio_dia": s.dia, "pagamento": "clt"}
		Banco.atualizar(s)
		var f: Dictionary = s.folhas[0]
		igual(f["bruto"], 270000)
		igual(f["dia_saldo"], Calendario.absoluto(ano, 2, 29 if ano == 2024 else 28))
		igual(Contratacao.proximos_pagamentos(s.emprego, s.dia)[1]["dia"], f["dia_saldo"])

func test_migracao_v10_preserva_salario_antigo_e_nao_duplica() -> void:
	var d := {"schema_version": 10, "dia": 27, "saldo": 150000,
		"emprego": {"candidatura": "a", "salario": 270000, "inicio_dia": 11, "pagamento": "dia_10", "folha_ate_mes": 0},
		"folhas": [{"candidatura": "a", "mes": 0, "inicio": 11, "fim": 30, "salario": 270000,
		"bruto": 180000, "liquido": 180000, "adiantamento": 0, "dia_saldo": 40, "pagamento": "dia_10", "pago_saldo": 0}]}
	var s := GameState.from_dict(d)
	igual(s.saldo, 150000)
	igual(s.dia, 27)
	igual(s.folhas[0]["bruto"], 180000)
	igual(s.folhas[0]["dias_base"], 30)
	igual(s.folhas[0]["dia_saldo"], Calendario.absoluto(2024, 2, 10))
	s.dia = Calendario.absoluto(2024, 2, 10)
	Banco.atualizar(s)
	igual(s.saldo, 330000)
	s = GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	Banco.atualizar(s)
	igual(s.saldo, 330000)
	igual(s.folhas.size(), 2)

func test_entrevista_e_inicio_pulam_feriado() -> void:
	var antes := Calendario.absoluto(2024, 4, 30)
	igual(ProcessoSeletivo.proximo_dia_util(antes, "Brasil"), Calendario.absoluto(2024, 5, 2))
	var proposta := Contratacao.montar_proposta({"pais": "Brasil", "dias_de_trabalho": [1,2,3,4,5]}, antes - 2)
	igual(proposta["inicio_dia"], Calendario.absoluto(2024, 5, 2))
