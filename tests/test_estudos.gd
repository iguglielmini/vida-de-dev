extends "res://tests/caso_de_teste.gd"
## DevLab V1 (ADR 0019): motor de estudos, acesso, XP sem farm, save schema 16.

func partida() -> GameState:
	var s := Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	s.dia = 8
	s.minuto = 10 * 60
	s.energia = 100
	return s

## Submission que satisfaz a classe pedida, montada a partir do catálogo.
func submission(d: Dictionary, classe: String) -> Dictionary:
	match str(d["modo"]):
		"layout":
			var c: Dictionary = d["config"]
			for m in c["mobile_cols"]:
				for t in c["desktop_cols"]:
					for g in c["gaps"]:
						for h in c["button_heights"]:
							var sub := {"mobile": int(m), "desktop": int(t), "gap": int(g), "altura": int(h)}
							if str(DevLabRegras.avaliar(d, sub).get("classe", "")) == classe:
								return sub
		"system":
			var c: Dictionary = d["config"]
			if classe == "correta":
				return {"arestas": (c["required"] as Array).duplicate()}
			return {"arestas": []}
		"qa":
			var c: Dictionary = d["config"]
			if classe == "correta":
				return {"casos": (c["required"] as Array).duplicate()}
			return {"casos": []}
		_:
			for a in d["alternativas"]:
				if str(a["classe"]) == classe:
					return {"alternativa": str(a["id"])}
	return {}

func iniciar_e_aplicar(s: GameState, id: String, classe: String) -> Dictionary:
	var r := Estudos.iniciar(s, id)
	verdadeiro(bool(r.get("ok", false)), "inicia %s: %s" % [id, str(r.get("motivo", ""))])
	if not bool(r.get("ok", false)):
		return {}
	return Estudos.aplicar(s, str(r["tentativa_id"]), submission(Estudos.desafio(id), classe))

func test_catalogo_canonico_com_ids_do_jogo() -> void:
	var lista := Estudos.catalogo()
	verdadeiro(lista.size() >= 25, "catálogo piloto")
	var ids := {}
	for d in lista:
		verdadeiro(not ids.has(d["id"]), "id único " + str(d["id"]))
		ids[d["id"]] = true
		verdadeiro(DevLabRegras.AREAS.has(str(d["area"])), "área do jogo: " + str(d["area"]))
		verdadeiro(int(d["faixa"]) >= 1 and int(d["faixa"]) <= 5)
		if str(d["modo"]) in ["debugger", "incident", "query", "ai"]:
			var classes := {}
			for a in d["alternativas"]:
				classes[str(a["classe"])] = int(classes.get(str(a["classe"]), 0)) + 1
			igual(d["alternativas"].size(), 4, "4 alternativas em " + str(d["id"]))
			igual(int(classes.get("correta", 0)), 1, "1 correta em " + str(d["id"]))
			igual(int(classes.get("parcial", 0)), 1, "1 parcial em " + str(d["id"]))
		verdadeiro(not submission(d, "correta").is_empty(), "há solução correta para " + str(d["id"]))

func test_tabela_aprovada() -> void:
	for faixa in 5:
		var c := DevLabRegras.custo(faixa + 1)
		igual(int(c["minutos"]), [20, 30, 40, 50, 60][faixa])
		igual(int(c["energia"]), [5, 7, 9, 11, 13][faixa])
		igual(int(c["xp_max"]), [15, 25, 35, 45, 55][faixa])

func test_bloqueios_de_acesso() -> void:
	var s := partida()
	igual(Estudos.motivo_bloqueio(s), "", "em casa e sem emprego pode estudar")
	var g := Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	verdadeiro(not Estudos.motivo_bloqueio(g).is_empty(), "distribuição inicial pendente bloqueia")
	s.minuto = GameClock.FIM_DIA
	verdadeiro(not Estudos.motivo_bloqueio(s).is_empty(), "fim do dia bloqueia")
	s.minuto = 600
	s.candidaturas = [{"id": "c1", "vaga": "v", "empresa": "Firma", "cargo": "Dev", "stack": "back", "nivel": "pleno", "etapa": "contratada", "dia_resultado": 1}]
	s.emprego = {"candidatura": "c1", "empresa": "Firma", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1}
	Trabalho.preparar(s)
	s.minuto = Trabalho.aviso_entrada(s)
	verdadeiro(not Estudos.motivo_bloqueio(s).is_empty(), "decisão de entrada bloqueia")
	Trabalho.agir(s, "iniciar")
	verdadeiro(not Estudos.motivo_bloqueio(s).is_empty(), "expediente em andamento bloqueia")
	s.trabalho["jornada"]["fechada"] = true
	s.trabalho["jornada"]["agenda_daily"]["status"] = "concluida"
	s.trabalho["jornada"]["agenda_daily"]["alerta"] = false
	igual(Estudos.motivo_bloqueio(s), "", "depois do expediente libera")

func test_faixa_bloqueada_e_energia_insuficiente_nao_iniciam() -> void:
	var s := partida()
	s.progressao["atributos"]["front"] = 20
	verdadeiro(not bool(Estudos.iniciar(s, "FE-02").get("ok", false)), "faixa 2 exige 21+")
	s.progressao["atributos"]["front"] = 21
	s.energia = 6
	verdadeiro(not bool(Estudos.iniciar(s, "FE-02").get("ok", false)), "faixa 2 custa 7 de energia")
	igual(Estudos.estado(s)["ativa"], {}, "nada aberto")
	s.energia = 7
	verdadeiro(bool(Estudos.iniciar(s, "FE-02").get("ok", false)))

func test_correta_paga_uma_vez_e_cobra_custo() -> void:
	var s := partida()
	var xp := int(s.progressao["xp"])
	var r := iniciar_e_aplicar(s, "FE-01", "correta")
	igual(str(r["classe"]), "correta")
	igual(int(r["xp"]), 15)
	igual(int(r["minutos"]), 20)
	igual(int(s.progressao["xp"]), xp + 15)
	igual(s.energia, 95)
	# Repetir o mesmo id de tentativa devolve o resultado, sem custo nem XP.
	var de_novo := Estudos.aplicar(s, str(r["tentativa_id"]), submission(Estudos.desafio("FE-01"), "correta"))
	verdadeiro(bool(de_novo.get("repetida", false)))
	igual(int(s.progressao["xp"]), xp + 15)
	igual(s.energia, 95)
	# Nova tentativa do mesmo desafio: já tem o melhor XP, paga 0, cobra custo.
	var outra := iniciar_e_aplicar(s, "FE-01", "correta")
	igual(int(outra["xp"]), 0)
	igual(int(s.progressao["xp"]), xp + 15)
	igual(s.energia, 90)
	igual(int(Estudos.estado(s)["historico"]["FE-01"]["tentativas"]), 2)

func test_parcial_depois_correta_paga_so_a_diferenca() -> void:
	var s := partida()
	s.progressao["atributos"]["front"] = 60
	var xp := int(s.progressao["xp"])
	igual(int(iniciar_e_aplicar(s, "FE-03", "parcial")["xp"]), 17)
	igual(int(iniciar_e_aplicar(s, "FE-03", "parcial")["xp"]), 0)
	igual(int(iniciar_e_aplicar(s, "FE-03", "correta")["xp"]), 18)
	igual(int(s.progressao["xp"]), xp + 35)
	igual(str(Estudos.estado(s)["historico"]["FE-03"]["melhor_classe"]), "correta")

func test_errada_cobra_custo_sem_xp_nem_bug_nem_confianca() -> void:
	var s := partida()
	var xp := int(s.progressao["xp"])
	var confianca = s.trabalho.get("confianca", null)
	var stacks := s.stacks.duplicate()
	var r := iniciar_e_aplicar(s, "BE-01", "errada")
	igual(str(r["classe"]), "errada")
	igual(int(r["xp"]), 0)
	igual(int(s.progressao["xp"]), xp)
	igual(s.energia, 95)
	igual(s.trabalho.get("confianca", null), confianca)
	igual(s.stacks, stacks, "estudo não sobe stack")

func test_submission_invalida_nao_cobra_e_mantem_tentativa() -> void:
	var s := partida()
	var r := Estudos.iniciar(s, "FE-01")
	var invalido := Estudos.aplicar(s, str(r["tentativa_id"]), {"alternativa": "nao-existe"})
	verdadeiro(not bool(invalido.get("ok", true)))
	igual(s.energia, 100)
	igual(str(Estudos.estado(s)["ativa"]["tentativa_id"]), str(r["tentativa_id"]), "tentativa continua aberta")
	verdadeiro(not bool(Estudos.aplicar(s, "outra", {"alternativa": "x"}).get("ok", true)), "id desconhecido recusa")

func test_cancelar_antes_de_confirmar_nao_custa() -> void:
	var s := partida()
	var r := Estudos.iniciar(s, "FE-01")
	verdadeiro(Estudos.cancelar(s, str(r["tentativa_id"])))
	igual(s.energia, 100)
	igual(Estudos.estado(s)["ativa"], {})
	verdadeiro(not bool(Estudos.aplicar(s, str(r["tentativa_id"]), submission(Estudos.desafio("FE-01"), "correta")).get("ok", true)), "cancelada não aplica")

func test_ids_de_tentativa_unicos_e_ordem_estavel() -> void:
	var s := partida()
	var a := str(Estudos.iniciar(s, "FE-01")["tentativa_id"])
	var b := str(Estudos.iniciar(s, "FE-01")["tentativa_id"])
	verdadeiro(a != b)
	var d := Estudos.desafio("FE-01")
	igual(DevLabRegras.embaralhar(d["alternativas"], hash(b)), DevLabRegras.embaralhar(d["alternativas"], hash(b)), "mesma semente, mesma ordem")

func test_relogio_para_no_aviso_de_entrada() -> void:
	var s := partida()
	s.candidaturas = [{"id": "c1", "vaga": "v", "empresa": "Firma", "cargo": "Dev", "stack": "back", "nivel": "pleno", "etapa": "contratada", "dia_resultado": 1}]
	s.emprego = {"candidatura": "c1", "empresa": "Firma", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1}
	Trabalho.preparar(s)
	var aviso := Trabalho.aviso_entrada(s)
	s.minuto = aviso - 10
	igual(Estudos.minutos_ate_evento(s, 60), 10, "para no aviso e descarta o resto")
	s.minuto = 7 * 60
	igual(Estudos.minutos_ate_evento(s, 20), 20, "sem evento no caminho")

func test_nivel_maximo_registra_sem_xp() -> void:
	var s := partida()
	s.progressao["xp"] = Progressao.xp_maximo()
	s.progressao["level"] = Progressao.MAX_LEVEL
	var r := iniciar_e_aplicar(s, "FE-01", "correta")
	igual(int(r["xp"]), 0)
	igual(int(s.progressao["level"]), Progressao.MAX_LEVEL)
	igual(str(Estudos.estado(s)["historico"]["FE-01"]["melhor_classe"]), "correta")

func test_save_schema_16_e_migracao_sem_retroativo() -> void:
	var s := partida()
	iniciar_e_aplicar(s, "FE-01", "correta")
	var copia := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(copia.estudos["historico"], s.estudos["historico"])
	igual(copia.estudos["aplicadas"].size(), 1)
	igual(GameState.SCHEMA_VERSION, 16)
	var antigo := s.to_dict()
	antigo["schema_version"] = 15
	antigo.erase("estudos")
	var migrado := GameState.from_dict(JSON.parse_string(JSON.stringify(antigo)))
	igual(migrado.estudos["historico"], {}, "save 15 entra vazio")
	igual(int(migrado.progressao["xp"]), int(s.progressao["xp"]), "XP não muda na migração")

func test_historico_de_aplicadas_e_limitado() -> void:
	var s := partida()
	s.energia = 100
	for i in Estudos.LIMITE_APLICADAS + 5:
		s.energia = 100
		iniciar_e_aplicar(s, "FE-01", "errada")
	verdadeiro(Estudos.estado(s)["aplicadas"].size() <= Estudos.LIMITE_APLICADAS)
