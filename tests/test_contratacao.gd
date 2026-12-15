extends "res://tests/caso_de_teste.gd"


func _proposta(s: GameState, vaga_id := "technorte_jr", mudancas := {}) -> Dictionary:
	var v := Catalogo.vaga(vaga_id).duplicate(true)
	v.merge(mudancas, true)
	ProcessoSeletivo.candidatar(s, v)
	var c := ProcessoSeletivo.situacao(s, str(v["id"]))
	c["etapa"] = "entrevista"
	ProcessoSeletivo.registrar_entrevista(s, c["id"], 100, 0)
	return c


func test_proposta_revela_salario_e_guarda_condicoes() -> void:
	var s := GameState.new()
	var c := _proposta(s, "technorte_jr", {"salario_oculto": true})
	igual(c["proposta"]["salario"], Catalogo.salario_da_vaga(Catalogo.vaga("technorte_jr"), s.regiao_grupo, s.regiao_lugar))
	igual(typeof(c["proposta"]["salario"]), TYPE_INT)
	igual(c["proposta"]["contrato"], "CLT presencial")
	igual(c["proposta"]["prazo"], 3 * 1440 + GameClock.FIM_DIA)
	igual(c["proposta"]["inicio_dia"], 4)
	igual(s.mensagens[-1]["acao"], {"tipo": "proposta", "candidatura": c["id"]})
	verdadeiro(not ProcessoSeletivo.lembretes(s).is_empty())


func test_proposta_independe_do_feed_e_da_regiao_atual() -> void:
	var s := Simulation.nova_partida({"semente": 42})
	var v: Dictionary = s.vagas[0].duplicate(true)
	ProcessoSeletivo.candidatar(s, v)
	var c := ProcessoSeletivo.situacao(s, v["id"])
	var salario := Catalogo.salario_da_vaga(v, s.regiao_grupo, s.regiao_lugar)
	s.vagas.clear()
	s.regiao_lugar = "São Paulo"
	c["etapa"] = "entrevista"
	ProcessoSeletivo.registrar_entrevista(s, c["id"], 100, 0)
	igual(c["proposta"]["salario"], salario)


func test_inicio_respeita_prazo_fim_de_semana_e_escala() -> void:
	var s := GameState.new()
	s.dia = 3 # quarta: prazo sexta, início segunda
	var c := _proposta(s)
	igual(c["proposta"]["inicio_dia"], 8)
	var outro := _proposta(s, "kaboom_jr", {"dias_de_trabalho": [6, 7], "escala": "Fim de semana"})
	igual(outro["proposta"]["inicio_dia"], 6)


func test_aceitar_cria_emprego_e_nao_duplica_efeitos() -> void:
	var s := GameState.new()
	var c := _proposta(s, "technorte_jr", {"dias_de_trabalho": [1, 2, 3, 4, 5, 6]})
	var saldo := s.saldo
	var estresse := s.estresse
	var eventos := Contratacao.aceitar(s, c["id"])
	verdadeiro(eventos.has("contratado") and eventos.has("mensagem_nova"))
	igual(c["etapa"], "contratada")
	igual(s.emprego["empresa"], c["empresa"])
	igual(s.emprego["cargo"], c["cargo"])
	igual(s.emprego["salario"], c["proposta"]["salario"])
	igual(s.dias_de_trabalho, [1, 2, 3, 4, 5, 6] as Array[int])
	igual(s.emprego["pagamentos"][0]["dia"], 15)
	igual(s.emprego["pagamentos"][1]["dia"], 30)
	igual(s.saldo, saldo, "assinar não antecipa salário")
	igual(s.estresse, clampi(estresse + int(Catalogo.chefe(s.emprego["chefe"])["estresse"]), 0, 100))
	var antes := s.to_dict()
	verdadeiro(Contratacao.aceitar(s, c["id"]).is_empty())
	verdadeiro(Contratacao.recusar(s, c["id"]).is_empty())
	igual(s.to_dict(), antes)
	s.dia = 100
	verdadeiro(not ProcessoSeletivo.pode_candidatar(s, c["vaga"]), "não se candidata ao próprio emprego")


func test_aceitar_no_ultimo_minuto_e_expirar_ao_dormir() -> void:
	var s := GameState.new()
	var c := _proposta(s)
	s.dia = 3
	s.minuto = GameClock.FIM_DIA
	verdadeiro(Contratacao.pode_responder(s, c))
	verdadeiro(Contratacao.aceitar(s, c["id"]).has("contratado"))
	var outro := GameState.new()
	var proposta := _proposta(outro)
	outro.dia = 3
	outro.minuto = GameClock.FIM_DIA
	var eventos := Simulation.dormir(outro)
	verdadeiro(eventos.has("proposta_expirada"))
	igual(proposta["etapa"], "proposta_expirada")
	verdadeiro(outro.emprego.is_empty())
	igual(ProcessoSeletivo.dias_para_refazer(outro, proposta["vaga"]), 30)
	var mensagens := outro.mensagens.size()
	ProcessoSeletivo.atualizar(outro)
	igual(outro.mensagens.size(), mensagens, "expira uma vez")


func test_acao_atrasada_nao_contrata_mesmo_sem_atualizar_relogio() -> void:
	var s := GameState.new()
	var c := _proposta(s)
	s.dia = 4
	var antes := s.to_dict()
	verdadeiro(Contratacao.aceitar(s, c["id"]).is_empty())
	verdadeiro(Contratacao.recusar(s, c["id"]).is_empty())
	verdadeiro(Contratacao.aceitar(s, "inexistente").is_empty())
	igual(s.to_dict(), antes)


func test_recusar_preserva_emprego_e_outros_processos() -> void:
	var s := GameState.new()
	var atual := _proposta(s)
	Contratacao.aceitar(s, atual["id"])
	var c := _proposta(s, "kaboom_jr")
	var emprego := s.emprego.duplicate(true)
	var saldo := s.saldo
	verdadeiro(Contratacao.recusar(s, c["id"]).has("proposta_recusada"))
	igual(c["etapa"], "proposta_recusada")
	igual(s.emprego, emprego)
	igual(s.saldo, saldo)
	igual(ProcessoSeletivo.dias_para_refazer(s, c["vaga"]), 30)
	verdadeiro(Contratacao.aceitar(s, c["id"]).is_empty())
	s.dia += 30
	verdadeiro(ProcessoSeletivo.pode_candidatar(s, c["vaga"]))


func test_trocar_emprego_preserva_processos_e_muda_chefe() -> void:
	var s := GameState.new()
	var a := _proposta(s)
	var b := _proposta(s, "kaboom_jr")
	ProcessoSeletivo.candidatar(s, Catalogo.vaga("itaqua_jr"))
	var terceira := s.candidaturas[-1].duplicate(true)
	Contratacao.aceitar(s, a["id"])
	igual(b["etapa"], "proposta")
	igual(s.candidaturas[-1], terceira)
	var chefe: String = s.emprego["chefe"]
	Contratacao.aceitar(s, b["id"])
	igual(s.emprego["candidatura"], b["id"])
	igual(a["etapa"], "encerrada")
	igual(b["etapa"], "contratada")
	igual(s.candidaturas[-1], terceira)
	verdadeiro(s.emprego["chefe"] != chefe)
	igual(s.emprego["pagamentos"][0]["dia"], 41, "PJ paga mês seguinte")


func test_chefe_deterministico_e_catalogo_variado() -> void:
	var s := GameState.new()
	s.semente = 42
	var c := _proposta(s)
	igual(Contratacao.sortear_chefe(s, c), Contratacao.sortear_chefe(s, c))
	var ids := {}
	for chefe in Catalogo.CHEFES:
		ids[chefe["id"]] = true
		verdadeiro(not chefe["aparencia"].is_empty())
		verdadeiro(not str(chefe["saudacao"]).is_empty())
		verdadeiro(chefe.has("estresse"))
	igual(ids.size(), Catalogo.CHEFES.size())
	verdadeiro(ids.size() >= 3)


func test_calendario_clt_pula_datas_anteriores_ao_inicio() -> void:
	var e := {"inicio_dia": 18, "pagamento": "clt"}
	var agenda := Contratacao.proximos_pagamentos(e, 12)
	igual(agenda[0]["dia"], 30)
	igual(agenda[1]["dia"], 46)
	agenda = Contratacao.proximos_pagamentos(e, 61)
	igual(agenda[0]["dia"], 75)
	igual(agenda[1]["dia"], 90)
	verdadeiro(Contratacao.proximos_pagamentos({}, 1).is_empty())


func test_calendario_pj_dia_10_e_quinto_util() -> void:
	var e := {"inicio_dia": 4, "pagamento": "dia_10"}
	var agenda := Contratacao.proximos_pagamentos(e, 4)
	igual(agenda[0]["dia"], 41)
	igual(agenda[1]["dia"], 70)
	e["pagamento"] = "quinto_util"
	agenda = Contratacao.proximos_pagamentos(e, 4)
	igual(agenda[0]["dia"], 38, "fevereiro começa quinta, quinto útil quarta")
	igual(agenda[1]["dia"], 67, "mês 3 começa sexta, quinto útil quinta")
	e["inicio_dia"] = 32
	igual(Contratacao.proximos_pagamentos(e, 32)[0]["dia"], 67, "nunca paga mês anterior ao início")
	igual(Contratacao.proximos_pagamentos(e, 100)[0]["dia"], 128)


## O calendário avança ao dormir e o Banco credita o adiantamento do dia 15 uma vez só.
func test_calendario_atualiza_ao_dormir_e_credita_uma_vez() -> void:
	var s := GameState.new()
	var c := _proposta(s)
	Contratacao.aceitar(s, c["id"])
	s.dia = 15
	var saldo := s.saldo
	Simulation.dormir(s)
	igual(s.emprego["pagamentos"][0]["dia"], 30)
	igual(s.emprego["pagamentos"][1]["dia"], 46)
	var adiantamento := int(s.folhas[0]["adiantamento"])
	verdadeiro(adiantamento > 0, "começou no dia 4, tem adiantamento no dia 15")
	igual(s.saldo, saldo + adiantamento)
	Simulation.dormir(s)
	igual(s.saldo, saldo + adiantamento, "não credita de novo")


func test_save_json_preserva_proposta_emprego_e_inteiros() -> void:
	var s := GameState.new()
	var c := _proposta(s)
	var b := _proposta(s, "kaboom_jr")
	Contratacao.aceitar(s, c["id"])
	var volta := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(volta.emprego, s.emprego)
	igual(typeof(volta.emprego["salario"]), TYPE_INT)
	igual(typeof(volta.emprego["inicio_dia"]), TYPE_INT)
	igual(typeof(volta.emprego["pagamentos"][0]["dia"]), TYPE_INT)
	igual(typeof(volta.emprego["dias_de_trabalho"][0]), TYPE_INT)
	var proposta := ProcessoSeletivo.candidatura(volta, b["id"])
	igual(typeof(proposta["proposta"]["prazo"]), TYPE_INT)
	verdadeiro(Contratacao.pode_responder(volta, proposta))
	verdadeiro(Contratacao.aceitar(volta, b["id"]).has("contratado"))
	igual(s.emprego["candidatura"], c["id"], "carregar cria cópia independente")


func _save_v5(com_mensagem: bool) -> Dictionary:
	var s := GameState.new()
	var c := _proposta(s)
	var d := s.to_dict()
	d["schema_version"] = 5
	d.erase("emprego")
	d["dia"] = 50
	d["candidaturas"][0].erase("proposta")
	d["candidaturas"][0].erase("condicoes")
	if com_mensagem:
		d["mensagens"][0]["acao"] = {}
		d["mensagens"][0]["lida"] = true
	else:
		d["mensagens"] = []
	igual(c["etapa"], "proposta")
	return d


func test_migracao_v5_recupera_proposta_sem_duplicar_mensagem() -> void:
	var d := _save_v5(true)
	var copia := d.duplicate(true)
	var s := GameState.from_dict(JSON.parse_string(JSON.stringify(d)))
	igual(s.to_dict()["schema_version"], GameState.SCHEMA_VERSION)
	verdadeiro(s.emprego.is_empty())
	igual(s.mensagens.size(), 1)
	igual(s.mensagens[0]["acao"]["tipo"], "proposta")
	verdadeiro(not s.mensagens[0]["lida"])
	igual(s.candidaturas[0]["proposta"]["prazo"], 52 * 1440 + GameClock.FIM_DIA)
	verdadeiro(Contratacao.pode_responder(s, s.candidaturas[0]))
	var outra := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(outra.mensagens.size(), 1)
	igual(outra.candidaturas[0]["proposta"], s.candidaturas[0]["proposta"])
	igual(d, copia, "migração não altera a entrada")
	verdadeiro(Contratacao.aceitar(s, s.candidaturas[0]["id"]).has("contratado"))


func test_migracao_recupera_mensagem_apagada_e_condicoes_do_feed() -> void:
	var d := _save_v5(false)
	d["vagas"] = [Catalogo.vaga("technorte_jr").duplicate(true)]
	d["vagas"][0]["salario"] = 0.6
	d["vagas"][0]["contrato"] = "PJ remoto"
	d["vagas"][0]["pagamento"] = "quinto_util"
	var s := GameState.from_dict(d)
	igual(s.mensagens.size(), 1)
	igual(s.candidaturas[0]["proposta"]["contrato"], "PJ remoto")
	igual(s.candidaturas[0]["proposta"]["pagamento"], "quinto_util")
	igual(s.candidaturas[0]["proposta"]["salario"], 420000)
	verdadeiro(Contratacao.aceitar(s, s.candidaturas[0]["id"]).has("contratado"))


func test_migracao_sem_vaga_e_save_antigo_sem_emprego() -> void:
	var d := _save_v5(false)
	d["candidaturas"][0]["vaga"] = "vaga_que_sumiu"
	var s := GameState.from_dict(d)
	verdadeiro(int(s.candidaturas[0]["proposta"]["salario"]) > 0)
	verdadeiro(Contratacao.aceitar(s, s.candidaturas[0]["id"]).has("contratado"))
	verdadeiro(GameState.from_dict({"schema_version": 5}).emprego.is_empty())


func test_dias_invalidos_usam_semana_padrao() -> void:
	var v := Catalogo.vaga("technorte_jr").duplicate(true)
	v["dias_de_trabalho"] = [0, 8]
	var condicoes := Contratacao.condicoes_da_vaga(v, "brasil", "Paraíba")
	igual(condicoes["dias_de_trabalho"], [1, 2, 3, 4, 5] as Array[int])
	v["dias_de_trabalho"] = [6.0, 6.0, 7.0]
	condicoes = Contratacao.condicoes_da_vaga(v, "brasil", "Paraíba")
	igual(condicoes["dias_de_trabalho"], [6, 7] as Array[int])


func test_fluxo_completo_da_candidatura_ao_contrato() -> void:
	var s := Simulation.nova_partida({"semente": 42})
	var v := Catalogo.vaga("technorte_jr").duplicate(true)
	v["ghosting"] = 0.0
	v["resposta"] = [180, 180]
	ProcessoSeletivo.candidatar(s, v)
	var c := ProcessoSeletivo.situacao(s, v["id"])
	Simulation.avancar_tempo(s, 180)
	igual(c["etapa"], "teste")
	ProcessoSeletivo.registrar_resultado(s, c["id"], 5)
	Simulation.dormir(s)
	Simulation.avancar_tempo(s, 60)
	igual(c["etapa"], "entrevista")
	Simulation.dormir(s)
	Simulation.avancar_tempo(s, 180)
	igual(ProcessoSeletivo.janela_entrevista(s, c), "aberta")
	ProcessoSeletivo.registrar_entrevista(s, c["id"], 70, 25)
	igual(c["etapa"], "proposta")
	var volta := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	verdadeiro(Contratacao.aceitar(volta, c["id"]).has("contratado"))
	igual(volta.emprego["inicio_dia"], 8)
	igual(volta.emprego["salario"], 320000)


func test_migracao_duas_propostas_da_mesma_empresa() -> void:
	var d := _save_v5(true)
	var outra: Dictionary = d["candidaturas"][0].duplicate(true)
	outra["id"] = "c3"
	outra["vaga"] = "segunda_vaga"
	d["candidaturas"].append(outra)
	d["contador_ids"] = 3
	var s := GameState.from_dict(d)
	igual(s.mensagens.size(), 2)
	igual(s.mensagens[0]["acao"]["candidatura"], s.candidaturas[0]["id"])
	igual(s.mensagens[1]["acao"]["candidatura"], "c3")
