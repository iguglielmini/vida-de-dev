extends "res://tests/caso_de_teste.gd"
## Expediente V2, lote 3 (ADR 0025): XP por ponto, fim do +1 stack, daily que não é
## atravessada por ações, "Não participar" e minigame preservado durante a daily.

func partida(area: String = "back", gate := true) -> GameState:
	var s := Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	if s.progressao.is_empty():
		s.progressao = Progressao.criar("autodidata")
	if gate:
		load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	s.dia = 8
	s.candidaturas = [{"id": "c1", "vaga": "v-teste", "empresa": "Firma do Café", "cargo": "Dev", "stack": area, "nivel": "pleno", "etapa": "contratada", "dia_resultado": 1}]
	s.emprego = {"candidatura": "c1", "empresa": "Firma do Café", "stack": area, "contrato": "PJ remoto", "inicio_dia": 1}
	Trabalho.preparar(s)
	return s

func iniciar(s: GameState) -> void:
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.agir(s, "entrar_daily")
	Trabalho.agir(s, "daily", 0)

func responder(s: GameState, id: int, tipo: String) -> Array[String]:
	s.trabalho["jornada"]["fase"] = "quadro"
	s.minuto = 600
	s.energia = 100
	Trabalho.agir(s, "tarefa", id)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	var valor := int(d["correta"])
	if tipo == "parcial":
		valor = int(d["parcial"])
	elif tipo == "errada":
		for i in 4:
			if i != int(d["correta"]) and i != int(d["parcial"]):
				valor = i
				break
	if d.get("tipo", "") == "pipeline":
		for passo in 2:
			Trabalho.agir(s, "responder", int(d["correta"]))
	return Trabalho.agir(s, "responder", valor)

func test_correta_paga_50_por_ponto_uma_vez() -> void:
	var s := partida()
	iniciar(s)
	var xp := int(s.progressao["xp"])
	var pontos := int(s.trabalho["sprint"]["tarefas"][1]["pontos"])
	var eventos := responder(s, 1, "correta")
	igual(int(s.progressao["xp"]), xp + 50 * pontos)
	verdadeiro(eventos.has("xp_ganho"))
	verdadeiro(s.trabalho["sprint"]["tarefas"][1]["xp_pago"])
	igual(int(s.trabalho["ultimo_xp"]["xp"]), 50 * pontos)
	# Card concluído não abre de novo; e o mesmo evento não credita duas vezes.
	verdadeiro(Trabalho.agir(s, "tarefa", 1).is_empty())
	var r := Progressao.conceder_xp(s, 50, "trabalho:c1:%s" % str(s.trabalho["sprint"]["tarefas"][1]["codigo"]))
	igual(r["motivo"], "evento_repetido")

func test_parcial_paga_atividade_e_bug_nao_paga() -> void:
	var s := partida()
	iniciar(s)
	var xp := int(s.progressao["xp"])
	var pontos := int(s.trabalho["sprint"]["tarefas"][1]["pontos"])
	responder(s, 1, "parcial")
	igual(int(s.progressao["xp"]), xp + 50 * pontos)
	var bug := int(s.trabalho["sprint"]["tarefas"].size()) - 1
	var antes := int(s.progressao["xp"])
	responder(s, bug, "correta")
	igual(s.trabalho["sprint"]["tarefas"][bug]["etapa"], "concluida")
	igual(int(s.progressao["xp"]), antes, "retrabalho de bug não dá XP")

func test_errada_nao_paga_e_depois_a_correta_paga() -> void:
	var s := partida()
	iniciar(s)
	var xp := int(s.progressao["xp"])
	responder(s, 1, "errada")
	igual(int(s.progressao["xp"]), xp)
	responder(s, 1, "correta")
	igual(int(s.progressao["xp"]), xp + 50 * int(s.trabalho["sprint"]["tarefas"][1]["pontos"]))

func test_distribuicao_inicial_pendente_bloqueia_o_expediente() -> void:
	var s := partida("back", false)
	verdadeiro(Progressao.gate_pendente(s))
	s.minuto = 540
	verdadeiro(not Trabalho.pode_iniciar(s), "não inicia carreira com distribuição pendente")
	verdadeiro(Trabalho.agir(s, "iniciar").is_empty())
	igual(str(s.trabalho.get("jornada", {}).get("fase", "pronto")), "pronto")
	igual(int(s.progressao["xp"]), Progressao.xp_limiar(Progressao.level(s)))

func test_sem_xp_retroativo_na_sprint_antiga() -> void:
	var s := partida()
	s.trabalho["sprint"] = {"dias": 12, "decorridos": 3, "entregas": 2, "tarefas": [
		{"id": 0, "desafio": 0, "variante": 0, "bug": false, "titulo": "A", "etapa": "concluida", "tentativas": 1},
		{"id": 1, "desafio": 1, "variante": 1, "bug": false, "titulo": "B", "etapa": "concluida", "tentativas": 2}]}
	var xp := int(s.progressao["xp"])
	var stacks := s.stacks.duplicate()
	Trabalho.atualizar(s)
	Simulation.dormir(s)
	igual(int(s.progressao["xp"]), xp)
	igual(s.stacks, stacks)

func test_acao_que_avanca_o_relogio_para_na_chamada_da_daily() -> void:
	var s := partida()
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	var hora := int(s.trabalho["jornada"]["agenda_daily"]["hora"])
	verdadeiro(s.minuto < hora)
	Trabalho.agir(s, "almoco")
	igual(s.minuto, hora, "almoço para no minuto da chamada")
	Trabalho.atualizar(s)
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "convocada")
	verdadeiro(s.trabalho["jornada"]["agenda_daily"]["alerta"])

func test_cumprir_restante_nao_vira_falta_na_daily() -> void:
	var s := partida()
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "cumprir")
	Trabalho.atualizar(s)
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "convocada")

func test_nao_participar_registra_uma_vez_sem_justificativa() -> void:
	var s := partida()
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.atualizar(s)
	var confianca := int(s.trabalho["confianca"])
	verdadeiro(not Trabalho.agir(s, "recusar_daily").is_empty())
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "recusada")
	igual(int(s.trabalho["confianca"]), confianca - AgendaTrabalho.CUSTO_RECUSA)
	verdadeiro(Trabalho.agir(s, "recusar_daily").is_empty(), "não duplica")
	s.minuto = 700
	Trabalho.atualizar(s)
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "recusada", "não vira falta depois")
	verdadeiro(s.trabalho["jornada"]["fase"] != "justificativa")

func test_daily_no_meio_do_minigame_preserva_o_desafio() -> void:
	var s := partida()
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	var a: Dictionary = s.trabalho["jornada"]["agenda_daily"]
	a["hora"] = 700
	a["proxima"] = 700
	a["limite"] = 730
	Trabalho.agir(s, "tarefa", 1)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	var pergunta := str(d["pergunta"])
	var prazo := int(d["prazo"])
	s.minuto = 600
	a["hora"] = 600
	a["proxima"] = 600
	a["limite"] = 630
	Trabalho.atualizar(s)
	verdadeiro(not Trabalho.agir(s, "entrar_daily").is_empty())
	igual(s.trabalho["jornada"]["fase"], "daily")
	Trabalho.agir(s, "daily", 0)
	igual(s.trabalho["jornada"]["fase"], "desafio")
	igual(str(s.trabalho["jornada"]["desafio"]["pergunta"]), pergunta)
	igual(int(s.trabalho["jornada"]["desafio"]["prazo"]), prazo + Trabalho.DURACAO_DAILY)

func test_save_preserva_xp_pago_e_ultimo_xp() -> void:
	var s := partida()
	iniciar(s)
	responder(s, 1, "correta")
	var copia := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(copia.trabalho["ultimo_xp"], s.trabalho["ultimo_xp"])
	verdadeiro(copia.trabalho["sprint"]["tarefas"][1]["xp_pago"])
	igual(copia.progressao["xp"], s.progressao["xp"])

func test_videochamada_tem_tres_respostas_na_ordem_das_acoes() -> void:
	var s := partida()
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	for fase in ["onboarding", "daily", "justificativa", "interrupcao"]:
		s.trabalho["jornada"]["fase"] = fase
		var video = load("res://ui/videochamada_trabalho.gd")
		verdadeiro(video != null and video.can_instantiate(), "script da videochamada carrega")
		if video == null or not video.can_instantiate():
			continue
		var c: Dictionary = video.conteudo(s)
		igual(c["respostas"].size(), 3, fase)
		verdadeiro(not str(c["fala"]).is_empty(), fase)
		igual(c["acao"], "justificar" if fase == "justificativa" else fase)

func test_conversa_diz_o_motivo_real() -> void:
	var s := partida()
	var V = load("res://ui/videochamada_trabalho.gd")
	verdadeiro(V != null and V.can_instantiate(), "script da videochamada carrega")
	if V == null or not V.can_instantiate():
		return
	s.trabalho["daily_pendente"] = true
	s.trabalho["daily_falta_dia"] = s.dia - 3
	verdadeiro(V.motivo_da_conversa(s).contains("No dia"), "daily perdida em outro dia")
	verdadeiro(not V.motivo_da_conversa(s).contains("hoje você entrou"), "sem atraso inventado")
	s.trabalho["daily_falta_dia"] = s.dia
	verdadeiro(V.motivo_da_conversa(s).contains("daily de hoje"))
	s.trabalho["daily_pendente"] = false
	s.trabalho["jornada"]["atraso"] = 20
	verdadeiro(V.motivo_da_conversa(s).contains("20 min"))

func test_adiar_daily_so_uma_vez_por_ocorrencia() -> void:
	var s := partida()
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.atualizar(s)
	verdadeiro(AgendaTrabalho.pode_adiar(s))
	verdadeiro(not Trabalho.agir(s, "adiar_daily").is_empty())
	igual(int(s.trabalho["jornada"]["agenda_daily"]["adiamentos"]), 1)
	Simulation.avancar_tempo(s, 5)
	Trabalho.atualizar(s)
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "convocada")
	verdadeiro(not AgendaTrabalho.pode_adiar(s), "segunda chamada não adia")
	verdadeiro(Trabalho.agir(s, "adiar_daily").is_empty())
	igual(int(s.trabalho["jornada"]["agenda_daily"]["adiamentos"]), 1)

func test_resultado_xp_e_bugs_uma_vez_apos_save() -> void:
	var s := partida()
	iniciar(s)
	s.trabalho["jornada"]["fase"] = "quadro"
	s.minuto = 600
	s.energia = 100
	Trabalho.agir(s, "tarefa", 1)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	Trabalho.agir(s, "responder", int(d["parcial"]))
	var xp := int(s.progressao["xp"])
	var cards := int(s.trabalho["sprint"]["tarefas"].size())
	var bugs := int(s.trabalho["sprint"]["tarefas"][1]["bugs"])
	var copia := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(int(copia.progressao["xp"]), xp)
	igual(copia.trabalho["sprint"]["tarefas"].size(), cards)
	# Replay do mesmo resultado no save carregado não gera bug nem XP de novo.
	copia.trabalho["jornada"]["fase"] = "desafio"
	copia.trabalho["jornada"]["desafio"] = d.duplicate(true)
	copia.trabalho["jornada"]["desafio"]["aplicado"] = true
	verdadeiro(Trabalho.agir(copia, "responder", int(d["parcial"])).is_empty())
	igual(int(copia.progressao["xp"]), xp)
	igual(copia.trabalho["sprint"]["tarefas"].size(), cards)
	igual(int(copia.trabalho["sprint"]["tarefas"][1]["bugs"]), bugs)
	var r := QuadroSprint.aplicar_resultado(copia, 1, "parcial")
	igual(int(r["bugs"]), 0)
	igual(copia.trabalho["sprint"]["tarefas"].size(), cards)

func test_daily_preserva_saldo_da_acao_interrompida() -> void:
	var s := partida()
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	var a: Dictionary = s.trabalho["jornada"]["agenda_daily"]
	var hora := int(a["hora"])
	s.minuto = hora - 20
	a["proxima"] = hora
	Trabalho.agir(s, "almoco")
	igual(s.minuto, hora, "almoço para na daily")
	igual(int(s.trabalho["jornada"]["saldo_acao"]["minutos"]), 40)
	Trabalho.atualizar(s)
	Trabalho.agir(s, "entrar_daily")
	Trabalho.agir(s, "daily", 0)
	igual(s.minuto, hora + Trabalho.DURACAO_DAILY + 40, "saldo do almoço retoma depois da daily")
	verdadeiro(not s.trabalho["jornada"].has("saldo_acao"))

func test_nao_participar_nao_vira_falta_ao_fechar_o_dia() -> void:
	var s := partida()
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.atualizar(s)
	Trabalho.agir(s, "recusar_daily")
	Simulation.dormir(s)
	verdadeiro(not s.trabalho.get("daily_pendente", false), "recusa avisada não pede justificativa")
