extends "res://tests/caso_de_teste.gd"
## Entrevista V2 (ADR 0023): catálogo, roteiro, embaralhamento, deltas, idempotência e registro real.


func _partida() -> GameState:
	return Simulation.nova_partida({"origem": "bootcamp"})


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 42
	return r


## Mesmo caminho do test_processo_seletivo: candidatura real até a etapa de entrevista.
func _ate_entrevista(s: GameState, vaga_id: String) -> Dictionary:
	ProcessoSeletivo.candidatar(s, Catalogo.vaga(vaga_id), _rng())
	var c := ProcessoSeletivo.situacao(s, vaga_id)
	c["teste_em"] = ProcessoSeletivo.agora(s) + 180
	c["sem_resposta"] = false
	Simulation.avancar_tempo(s, 180)
	ProcessoSeletivo.registrar_resultado(s, c["id"], 10)
	Simulation.dormir(s)
	Simulation.avancar_tempo(s, 60)
	return c


func _dados() -> Dictionary:
	return DialogoEntrevista.carregar()


## Catálogo mínimo controlado: uma árvore de cada categoria, deltas conhecidos.
func _mini() -> Dictionary:
	var tecnica := {"id": "t", "categoria": "tecnica", "especializacao": "front", "senioridades": ["junior"],
		"perfil": "tech_lead", "inicio": "a", "nos": [
			{"id": "a", "fala": "A?", "opcoes": [
				{"id": "a1", "texto": "um", "impressao": 5, "reacao": "r", "proximo": "b"},
				{"id": "a2", "texto": "dois", "impressao": -3, "reacao": "r", "proximo": "c"},
				{"id": "a3", "texto": "três", "impressao": 2, "reacao": "r", "proximo": "b"},
				{"id": "a4", "texto": "quatro", "impressao": 0, "reacao": "r", "proximo": "c"}]},
			{"id": "b", "fala": "B?", "opcoes": [
				{"id": "b1", "texto": "x", "impressao": 5, "reacao": "r", "proximo": null},
				{"id": "b2", "texto": "y", "impressao": -3, "reacao": "r", "proximo": null}]},
			{"id": "c", "fala": "C?", "opcoes": [
				{"id": "c1", "texto": "x", "impressao": 4, "reacao": "r", "proximo": null},
				{"id": "c2", "texto": "y", "impressao": -1, "reacao": "r", "proximo": null}]}]}
	var comp1 := tecnica.duplicate(true)
	comp1["id"] = "c1"
	comp1["categoria"] = "comportamental"
	comp1["especializacao"] = "comportamental"
	comp1["perfil"] = "rh"
	var comp2 := comp1.duplicate(true)
	comp2["id"] = "c2"
	var fim := {"id": "f", "categoria": "fechamento", "especializacao": "comportamental", "senioridades": ["junior"],
		"perfil": "rh", "inicio": "z", "nos": [{"id": "z", "fala": "Z?", "opcoes": [
			{"id": "z1", "texto": "p", "impressao": 5, "reacao": "r", "proximo": null},
			{"id": "z2", "texto": "q", "impressao": -2, "reacao": "r", "proximo": null}]}]}
	return {"schema_version": 1, "entrevistas": [tecnica, comp1, comp2, fim]}


func _candidatura_exemplo(stack := "front", nivel := "junior", recrutador := "lia") -> Dictionary:
	return {"id": "", "empresa": "Exemplo", "cargo": "Dev", "nivel": nivel, "stack": stack,
		"recrutador": recrutador, "entrevista_em": 0}


func _opcao_com_delta(sessao: Dictionary, delta: int) -> String:
	for o in DialogoEntrevista.pergunta_atual(sessao)["opcoes"]:
		if int(o["impressao"]) == delta:
			return o["id"]
	return ""


## Responde sempre com a maior (ou menor) alternativa até o fim.
func _responder_tudo(sessao: Dictionary, melhor: bool) -> void:
	var guarda := 0
	while not sessao["finalizada"] and guarda < 20:
		guarda += 1
		var opcoes: Array = DialogoEntrevista.pergunta_atual(sessao)["opcoes"]
		var alvo: Dictionary = opcoes[0]
		for o in opcoes:
			if (melhor and int(o["impressao"]) > int(alvo["impressao"])) or (not melhor and int(o["impressao"]) < int(alvo["impressao"])):
				alvo = o
		DialogoEntrevista.escolher(sessao, alvo["id"])


func test_catalogo_do_jogo_e_valido() -> void:
	var dados := _dados()
	igual(DialogoEntrevista.validar(dados), [] as Array[String], "catálogo sem erro")
	var opcoes := 0
	for e in dados["entrevistas"]:
		for no in e["nos"]:
			opcoes += no["opcoes"].size()
	igual(dados["entrevistas"].size(), 17, "árvores")
	igual(opcoes, 188, "alternativas")


func test_validador_pega_erros() -> void:
	var casos := {
		"ciclo": func(d): d["entrevistas"][0]["nos"][1]["opcoes"][0]["proximo"] = "a",
		"destino inexistente": func(d): d["entrevistas"][0]["nos"][1]["opcoes"][0]["proximo"] = "nada",
		"delta acima": func(d): d["entrevistas"][0]["nos"][0]["opcoes"][0]["impressao"] = 6,
		"delta abaixo": func(d): d["entrevistas"][0]["nos"][0]["opcoes"][0]["impressao"] = -4,
		"delta quebrado": func(d): d["entrevistas"][0]["nos"][0]["opcoes"][0]["impressao"] = 2.5,
		"nó órfão": func(d): d["entrevistas"][0]["nos"].append({"id": "solto", "fala": "?", "opcoes": [
			{"id": "s1", "texto": "a", "impressao": 1, "reacao": "r", "proximo": null},
			{"id": "s2", "texto": "b", "impressao": 2, "reacao": "r", "proximo": null}]}),
		"caminho curto": func(d): d["entrevistas"][0]["nos"][0]["opcoes"][1]["proximo"] = null,
		"sem ramificação": func(d):
			for o in d["entrevistas"][0]["nos"][0]["opcoes"]:
				o["proximo"] = "b",
		"id repetido": func(d): d["entrevistas"][2]["id"] = "c1",
		"opção repetida": func(d): d["entrevistas"][0]["nos"][0]["opcoes"][1]["id"] = "a1",
		"sem rota livre": func(d):
			for o in d["entrevistas"][0]["nos"][1]["opcoes"]:
				o["requer"] = {"front": 3},
		"mesmo peso": func(d):
			for o in d["entrevistas"][3]["nos"][0]["opcoes"]:
				o["impressao"] = 1,
		"texto vazio": func(d): d["entrevistas"][0]["nos"][0]["opcoes"][2]["texto"] = " ",
		"schema": func(d): d["schema_version"] = 2,
		"tradução de resultado inexistente": func(d): d["traducoes"] = {"contratado": ["Tradução: x"]},
		"tradução vazia": func(d): d["traducoes"] = {"aprovado": [" "]},
	}
	igual(DialogoEntrevista.validar(_mini()).filter(func(e): return not str(e).begins_with("cobertura")), [], "mini válido")
	for nome in casos:
		var d := _mini()
		casos[nome].call(d)
		var erros := DialogoEntrevista.validar(d).filter(func(e): return not str(e).begins_with("cobertura"))
		verdadeiro(not erros.is_empty(), "validador pega: %s" % nome)


func test_cobertura_de_cada_vaga_do_mvp() -> void:
	var dados := _dados()
	var tabela := DialogoEntrevista.cobertura(dados)
	for stack in DialogoEntrevista.STACKS_DO_JOGO:
		for nivel in DialogoEntrevista.NIVEIS_DO_JOGO:
			var ids: Array = tabela["%s|%s" % [stack, nivel]]
			verdadeiro(not ids.is_empty(), "técnica para %s %s" % [stack, nivel])
			for id in ids:
				verdadeiro(not str(id).begins_with("ia_") and not str(id).begins_with("qa_"), "IA e QA ficam fora do MVP")
	verdadeiro("backend_incidente" in tabela["back|senior"], "back da vaga = backend do catálogo")
	verdadeiro("mobile_offline" in tabela["mobile|junior"])
	verdadeiro("dados_pipeline" in tabela["dados|senior"])


func test_roteiro_tem_sete_respostas_em_toda_vaga() -> void:
	var dados := _dados()
	igual(ProcessoSeletivo.PERGUNTAS_ENTREVISTA, DialogoEntrevista.RESPOSTAS_TOTAIS)
	var s := _partida()
	for stack in DialogoEntrevista.STACKS_DO_JOGO:
		for nivel in DialogoEntrevista.NIVEIS_DO_JOGO:
			for r in Catalogo.RECRUTADORES:
				for semente in [1, 77, 9001]:
					var sessao := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo(stack, nivel, r["id"]), dados, semente)
					var ctx := "%s %s %s %d" % [stack, nivel, r["id"], semente]
					igual(sessao["roteiro"].size(), 4, ctx)
					igual(sessao["total"], 7, ctx)
					var categorias: Array = []
					var unicos := {}
					for aid in sessao["roteiro"]:
						categorias.append(sessao["arvores"][aid]["categoria"])
						unicos[aid] = true
					igual(unicos.size(), 4, "árvores diferentes " + ctx)
					igual(categorias[0], "comportamental", ctx)
					igual(categorias[1], "tecnica", ctx)
					igual(categorias[3], "fechamento", ctx)
					_responder_tudo(sessao, semente % 2 == 0)
					igual(DialogoEntrevista.respondidas(sessao), 7, "fim em 7 " + ctx)


func test_perfil_de_quem_entrevista_puxa_as_arvores() -> void:
	var dados := _dados()
	var s := _partida()
	for semente in range(10):
		var tech := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo("back", "pleno", "davi"), dados, semente)
		igual(tech["roteiro"][3], "fechamento_tecnico", "Tech Lead fecha com pergunta técnica")
		var rh := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo("back", "pleno", "lia"), dados, semente)
		igual(rh["roteiro"][3], "fechamento_perguntas", "RH fecha com perguntas")
		var gestor := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo("back", "pleno", "rogerio"), dados, semente)
		igual(gestor["roteiro"][0], "comportamental_conflito", "gestor puxa a árvore de conflito")


func test_semente_fixa_repete_roteiro_e_ordem() -> void:
	var dados := _dados()
	var s := _partida()
	var c := _candidatura_exemplo("dados", "pleno", "carol")
	var a := DialogoEntrevista.nova_sessao(s, c, dados, 1234)
	var b := DialogoEntrevista.nova_sessao(s, c, dados, 1234)
	igual(a["roteiro"], b["roteiro"])
	while not a["finalizada"]:
		var pa := DialogoEntrevista.pergunta_atual(a)
		var pb := DialogoEntrevista.pergunta_atual(b)
		igual(pa, pb, "mesma pergunta e mesma ordem")
		DialogoEntrevista.escolher(a, pa["opcoes"][1]["id"])
		DialogoEntrevista.escolher(b, pb["opcoes"][1]["id"])
	igual(a["impressao"], b["impressao"])
	igual(a["nervoso"], b["nervoso"])
	# A semente de uma candidatura real depende do horário: remarcar = outra tentativa.
	var real := {"id": "c7", "entrevista_em": 2040}
	igual(DialogoEntrevista.semente_da_candidatura(real), DialogoEntrevista.semente_da_candidatura(real.duplicate()))
	var remarcada := real.duplicate()
	remarcada["entrevista_em"] = 3480
	verdadeiro(DialogoEntrevista.semente_da_candidatura(real) != DialogoEntrevista.semente_da_candidatura(remarcada))


func test_ordem_muda_entre_sementes_sem_separar_os_dados() -> void:
	var dados := _dados()
	var s := _partida()
	var c := _candidatura_exemplo("front", "pleno", "davi")
	var ordens := {}
	var por_id := {}
	for e in dados["entrevistas"]:
		for no in e["nos"]:
			for o in no["opcoes"]:
				por_id[DialogoEntrevista.id_global(e["id"], o["id"])] = o
	for semente in range(40):
		var sessao := DialogoEntrevista.nova_sessao(s, c, dados, semente)
		var p := DialogoEntrevista.pergunta_atual(sessao)
		var ids: Array = []
		for o in p["opcoes"]:
			ids.append(o["id"])
			var original: Dictionary = por_id[o["id"]]
			igual(o["texto"], original["texto"], "texto junto do id")
			igual(o["impressao"], int(original["impressao"]), "delta junto do id")
			igual(o["reacao"], original["reacao"], "reação junto do id")
			igual(o["proximo"], original["proximo"], "destino junto do id")
		ordens[str(ids)] = true
	verdadeiro(ordens.size() >= 6, "sementes diferentes dão ordens diferentes (%d)" % ordens.size())


func test_ordem_nao_reembaralha_ao_consultar() -> void:
	var sessao := DialogoEntrevista.nova_sessao(_partida(), _candidatura_exemplo(), _dados(), 5)
	var primeira := DialogoEntrevista.ordem_do_no(sessao)
	for i in 10:
		igual(DialogoEntrevista.ordem_do_no(sessao), primeira, "consulta %d" % i)
		igual(DialogoEntrevista.pergunta_atual(sessao)["opcoes"].map(func(o): return o["id"]), primeira)
	# Mexer na cópia devolvida não muda a ordem guardada.
	var copia := DialogoEntrevista.ordem_do_no(sessao)
	copia.reverse()
	igual(DialogoEntrevista.ordem_do_no(sessao), primeira)


func test_deltas_extremos_e_nervoso_derivado() -> void:
	var s := _partida()
	var sessao := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo(), _mini(), 3)
	sessao["impressao"] = 50
	sessao["nervoso"] = 30
	var r := DialogoEntrevista.escolher(sessao, _opcao_com_delta(sessao, -3))
	igual(r["delta"], -3)
	igual(sessao["impressao"], 47, "−3 direto na impressão")
	igual(sessao["nervoso"], 38, "delta ≤ 0: nervoso +8")
	r = DialogoEntrevista.escolher(sessao, _opcao_com_delta(sessao, 4))
	igual(sessao["impressao"], 51)
	igual(sessao["nervoso"], 34, "delta 4: nervoso −4")
	igual(DialogoEntrevista.nervoso_do_delta(5), -4)
	igual(DialogoEntrevista.nervoso_do_delta(3), 2)
	igual(DialogoEntrevista.nervoso_do_delta(1), 2)
	igual(DialogoEntrevista.nervoso_do_delta(0), 8)
	igual(DialogoEntrevista.nervoso_do_delta(-3), 8)
	var dados := _mini()
	var outra := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo(), dados, 3)
	outra["impressao"] = 50
	DialogoEntrevista.escolher(outra, _opcao_com_delta(outra, 5))
	igual(outra["impressao"], 55, "+5 direto na impressão")


func test_impressao_e_nervoso_ficam_entre_0_e_100() -> void:
	var s := _partida()
	var sessao := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo(), _mini(), 3)
	sessao["impressao"] = 98
	sessao["nervoso"] = 2
	DialogoEntrevista.escolher(sessao, _opcao_com_delta(sessao, 5))
	igual(sessao["impressao"], 100)
	igual(sessao["nervoso"], 0)
	sessao["impressao"] = 1
	sessao["nervoso"] = 97
	DialogoEntrevista.escolher(sessao, _opcao_com_delta(sessao, -3))
	igual(sessao["impressao"], 0)
	igual(sessao["nervoso"], 100)


func test_escolha_vale_uma_vez() -> void:
	var s := _partida()
	var sessao := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo(), _dados(), 11)
	var id: String = DialogoEntrevista.pergunta_atual(sessao)["opcoes"][0]["id"]
	verdadeiro(not DialogoEntrevista.escolher(sessao, id).is_empty())
	var depois: int = sessao["impressao"]
	igual(DialogoEntrevista.escolher(sessao, id), {}, "toque duplo não conta de novo")
	igual(DialogoEntrevista.escolher(sessao, "inexistente:x"), {}, "id fora do nó")
	igual(sessao["impressao"], depois)
	igual(DialogoEntrevista.respondidas(sessao), 1)
	_responder_tudo(sessao, true)
	igual(DialogoEntrevista.escolher(sessao, id), {}, "depois do fim nada muda")
	igual(DialogoEntrevista.respondidas(sessao), 7)


func test_todos_os_caminhos_terminam() -> void:
	# Percorre cada alternativa de cada nó de cada árvore pelo próprio motor.
	var dados := _dados()
	var s := _partida()
	for e in dados["entrevistas"]:
		var esperado: int = DialogoEntrevista.CATEGORIAS[e["categoria"]]
		var pilha: Array = [[]]
		var caminhos := 0
		while not pilha.is_empty():
			var prefixo: Array = pilha.pop_back()
			var sessao := {"candidatura": "", "stack": "front", "nivel": "junior", "perfil": "rh", "semente": 1,
				"roteiro": [e["id"]], "arvores": {e["id"]: e}, "passo": 0, "no": e["inicio"],
				"impressao": 50, "nervoso": 25, "respostas": [], "ordens": {}, "total": esperado,
				"finalizada": false, "encerrada_antes": false, "registrada": false}
			for id in prefixo:
				DialogoEntrevista.escolher(sessao, id)
			if sessao["finalizada"]:
				caminhos += 1
				igual(DialogoEntrevista.respondidas(sessao), esperado, "%s %s" % [e["id"], str(prefixo)])
				continue
			verdadeiro(prefixo.size() < esperado, "%s sem fim" % e["id"])
			if prefixo.size() >= esperado:
				continue
			for o in DialogoEntrevista.pergunta_atual(sessao)["opcoes"]:
				pilha.append(prefixo + [o["id"]])
		verdadeiro(caminhos >= 4, "%s tem caminhos" % e["id"])


func test_desligar_antes_registra_com_a_impressao_atual() -> void:
	var s := _partida()
	var c := _ate_entrevista(s, "kaboom_jr")
	igual(c["etapa"], "entrevista")
	var sessao := DialogoEntrevista.nova_sessao(s, c)
	DialogoEntrevista.escolher(sessao, DialogoEntrevista.pergunta_atual(sessao)["opcoes"][0]["id"])
	DialogoEntrevista.escolher(sessao, DialogoEntrevista.pergunta_atual(sessao)["opcoes"][0]["id"])
	DialogoEntrevista.encerrar(sessao)
	verdadeiro(sessao["finalizada"] and sessao["encerrada_antes"])
	igual(DialogoEntrevista.escolher(sessao, "x"), {}, "desligou, não responde mais")
	var nota := DialogoEntrevista.nota(sessao)
	var eventos := DialogoEntrevista.registrar(s, sessao)
	verdadeiro(not eventos.is_empty())
	igual(c["nota_entrevista"], nota, "nota real registrada")
	igual(c["etapa"], "proposta" if nota >= 55 else "reprovada")
	igual(DialogoEntrevista.registrar(s, sessao), [] as Array[String], "registro só uma vez")


func test_aprovar_gera_proposta_sem_contratar() -> void:
	var s := _partida()
	var c := _ate_entrevista(s, "kaboom_jr")
	var sessao := DialogoEntrevista.nova_sessao(s, c)
	_responder_tudo(sessao, true)
	verdadeiro(DialogoEntrevista.nota(sessao) >= DialogoEntrevista.meta(sessao))
	var eventos := DialogoEntrevista.registrar(s, sessao)
	verdadeiro(eventos.has("entrevista_aprovada"))
	igual(c["etapa"], "proposta", "aprovação vira proposta")
	verdadeiro(s.emprego.is_empty(), "fim de entrevista não é contratação")


func test_reprovar_manda_retorno_do_rh() -> void:
	var s := _partida()
	var c := _ate_entrevista(s, "kaboom_jr")
	var sessao := DialogoEntrevista.nova_sessao(s, c)
	_responder_tudo(sessao, false)
	var mensagens := s.mensagens.size()
	verdadeiro(DialogoEntrevista.registrar(s, sessao).has("entrevista_reprovada"))
	igual(c["etapa"], "reprovada")
	igual(s.mensagens.size(), mensagens + 1, "retorno satírico do RH")


func test_nervoso_no_limite_desconta_dez() -> void:
	var sessao := DialogoEntrevista.nova_sessao(_partida(), _candidatura_exemplo(), _dados(), 8)
	sessao["impressao"] = 70
	sessao["nervoso"] = 80
	igual(DialogoEntrevista.nota(sessao), 60)
	sessao["nervoso"] = 79
	igual(DialogoEntrevista.nota(sessao), 70)


func test_modo_exemplo_nao_registra() -> void:
	var s := _partida()
	var sessao := DialogoEntrevista.nova_sessao(s, _candidatura_exemplo(), _dados(), 2)
	_responder_tudo(sessao, true)
	igual(DialogoEntrevista.registrar(s, sessao), [] as Array[String])
	igual(s.candidaturas.size(), 0)


func test_save_nao_ganha_campo_novo() -> void:
	var s := _partida()
	var c := _ate_entrevista(s, "kaboom_jr")
	var antes := s.to_dict()
	var sessao := DialogoEntrevista.nova_sessao(s, c)
	DialogoEntrevista.escolher(sessao, DialogoEntrevista.pergunta_atual(sessao)["opcoes"][0]["id"])
	igual(s.to_dict(), antes, "responder não mexe no save antes do fim")
	_responder_tudo(sessao, true)
	DialogoEntrevista.registrar(s, sessao)
	igual(GameState.SCHEMA_VERSION, 15)
	var dados := s.to_dict()
	igual(dados.keys(), antes.keys(), "mesmos campos de save")
	# A candidatura fica com os mesmos campos do registro direto do domínio (fluxo V1).
	var gemea := _partida()
	var cg := _ate_entrevista(gemea, "kaboom_jr")
	ProcessoSeletivo.registrar_entrevista(gemea, cg["id"], int(sessao["impressao"]), int(sessao["nervoso"]))
	var chaves := c.keys()
	chaves.sort()
	var chaves_gemea := cg.keys()
	chaves_gemea.sort()
	igual(chaves, chaves_gemea, "mesmos campos de candidatura")
	var volta := GameState.from_dict(dados)
	igual(ProcessoSeletivo.candidatura(volta, c["id"])["etapa"], "proposta")


func test_recrutadores_com_arte_paper_doll() -> void:
	for r in Catalogo.RECRUTADORES:
		verdadeiro(CatalogoPaper.combinacao_pronta(r["aparencia"]), "%s usa Paper Doll" % r["id"])
	igual(Catalogo.recrutador("davi")["aparencia"]["cabelo"], "curto")
	igual(Catalogo.recrutador("caio")["aparencia"]["cabelo"], "curto")


func test_status_final_vem_do_dominio() -> void:
	var s := _partida()
	var c := _ate_entrevista(s, "kaboom_jr")
	var sessao := DialogoEntrevista.nova_sessao(s, c)
	igual(DialogoEntrevista.estado_final(s, sessao), "nao_registrada", "antes do registro não há resultado")
	_responder_tudo(sessao, true)
	igual(DialogoEntrevista.estado_final(s, sessao), "nao_registrada", "fim da conversa sozinho não muda a etapa")
	DialogoEntrevista.registrar(s, sessao)
	igual(DialogoEntrevista.estado_final(s, sessao), "proposta")
	igual(c["etapa"], "proposta")
	# Aceitar ou não a proposta depois não reescreve o resultado da entrevista.
	c["etapa"] = "contratada"
	igual(DialogoEntrevista.estado_final(s, sessao), "proposta")
	var s2 := _partida()
	var c2 := _ate_entrevista(s2, "kaboom_jr")
	var ruim := DialogoEntrevista.nova_sessao(s2, c2)
	_responder_tudo(ruim, false)
	DialogoEntrevista.registrar(s2, ruim)
	igual(DialogoEntrevista.estado_final(s2, ruim), "reprovada")
	var treino := DialogoEntrevista.nova_sessao(s2, _candidatura_exemplo(), _dados(), 3)
	igual(DialogoEntrevista.estado_final(s2, treino), "exemplo")


func test_traducao_satirica_estavel_e_separada() -> void:
	var dados := _dados()
	for chave in DialogoEntrevista.RESULTADOS_TRADUZIDOS:
		verdadeiro(not (dados["traducoes"][chave] as Array).is_empty(), "frases para %s" % chave)
	var sessao := DialogoEntrevista.nova_sessao(_partida(), _candidatura_exemplo(), dados, 11)
	_responder_tudo(sessao, true)
	var t := DialogoEntrevista.traducao(sessao, dados)
	verdadeiro(t.begins_with("Tradução:"))
	igual(DialogoEntrevista.traducao(sessao, dados), t, "mesma semente, mesma frase")
	verdadeiro(dados["traducoes"]["aprovado"].has(t))
	verdadeiro(not t.to_lower().contains("contratad"), "sátira não promete contrato")
	var cedo := DialogoEntrevista.nova_sessao(_partida(), _candidatura_exemplo(), dados, 11)
	DialogoEntrevista.encerrar(cedo)
	verdadeiro(dados["traducoes"]["desligou"].has(DialogoEntrevista.traducao(cedo, dados)))
	var fraca := DialogoEntrevista.nova_sessao(_partida(), _candidatura_exemplo(), dados, 11)
	_responder_tudo(fraca, false)
	verdadeiro(dados["traducoes"]["reprovado"].has(DialogoEntrevista.traducao(fraca, dados)))
