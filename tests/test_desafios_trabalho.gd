extends "res://tests/caso_de_teste.gd"

func partida(area: String = "back") -> GameState:
	var s := Simulation.nova_partida({"semente": 42})
	s.dia = 8 # Segunda-feira sem feriado.
	s.emprego = {"candidatura": "teste", "stack": area, "contrato": "PJ remoto", "inicio_dia": 1}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.agir(s, "entrar_daily")
	Trabalho.agir(s, "daily", 0)
	return s

func test_areas_tem_quatro_alternativas_e_persistem() -> void:
	for area in DesafiosTrabalho.CATALOGO:
		var s := partida(area)
		Trabalho.agir(s, "tarefa", 0)
		var d: Dictionary = s.trabalho["jornada"]["desafio"]
		igual(d["stack"], area)
		igual(d["opcoes"].size(), 4)
		verdadeiro(d["correta"] != d["parcial"])
		Trabalho.agir(s, "selecionar", int(d["correta"]))
		var copia := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
		igual(copia.trabalho["jornada"]["desafio"], d)

func test_parcial_conclui_e_abre_card_de_dois_bugs_sem_entrega_duplicada() -> void:
	var s := partida()
	var total := int(s.trabalho["sprint"]["tarefas"].size())
	Trabalho.agir(s, "tarefa", 0)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	Trabalho.agir(s, "responder", int(d["parcial"]))
	var tarefa: Dictionary = s.trabalho["sprint"]["tarefas"][0]
	igual(tarefa["etapa"], "concluida")
	verdadeiro(tarefa["bug"])
	igual(tarefa["bugs"], 2)
	igual(s.trabalho["sprint"]["entregas"], 1)
	igual(s.trabalho["sprint"]["tarefas"].size(), total + 1)
	var bug: Dictionary = s.trabalho["sprint"]["tarefas"][total]
	igual(bug["tipo"], "bug")
	igual(bug["pontos"], 2)
	verdadeiro(Trabalho.agir(s, "responder", 0).is_empty())

func test_poderes_niveis_uso_unico_e_eliminacoes_seguras() -> void:
	var s := partida()
	Trabalho.agir(s, "tarefa", 0)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	s.stacks["back"] = 0
	verdadeiro(not DesafiosTrabalho.poder(s, 0))
	s.stacks["back"] = 1
	verdadeiro(DesafiosTrabalho.poder(s, 0))
	verdadeiro(not DesafiosTrabalho.poder(s, 0))
	igual(d["eliminadas"].size(), 1)
	verdadeiro(not d["eliminadas"].has(d["parcial"]))
	verdadeiro(not DesafiosTrabalho.poder(s, 1))
	s.stacks["back"] = 3
	var prazo := int(d["prazo"])
	verdadeiro(DesafiosTrabalho.poder(s, 1))
	igual(d["prazo"], prazo + 30)
	verdadeiro(not DesafiosTrabalho.poder(s, 1))
	verdadeiro(DesafiosTrabalho.poder(s, 2))
	igual(d["eliminadas"].size(), 3)
	verdadeiro(not d["eliminadas"].has(d["correta"]))
	verdadeiro(Trabalho.agir(s, "responder", int(d["eliminadas"][0])).is_empty())

func test_claudete_so_dados_no_maximo_e_progressao_limitada() -> void:
	var s := partida("dados")
	Trabalho.agir(s, "tarefa", 0)
	s.stacks["dados"] = 4
	verdadeiro(Trabalho.agir(s, "poder", 3).is_empty())
	s.stacks["dados"] = 5
	verdadeiro(not Trabalho.agir(s, "poder", 3).is_empty())
	igual(s.trabalho["sprint"]["tarefas"][0]["etapa"], "concluida")
	igual(s.stacks["dados"], 5)
	var outro := partida("front")
	outro.stacks["front"] = 5
	Trabalho.agir(outro, "tarefa", 0)
	verdadeiro(Trabalho.agir(outro, "poder", 3).is_empty())

func test_entregas_nao_aumentam_stack_legada() -> void:
	# Lote 3: a regra de +1 stack a cada 3 entregas foi descontinuada; o valor antigo fica.
	var s := partida("front")
	s.stacks["front"] = 2
	for id in [0, 1, 2, 3]:
		s.trabalho["jornada"]["fase"] = "quadro"
		s.minuto = 600
		s.energia = 100
		Trabalho.agir(s, "tarefa", id)
		var d: Dictionary = s.trabalho["jornada"]["desafio"]
		Trabalho.agir(s, "responder", int(d["correta"]))
	igual(s.stacks["front"], 2)

func test_poder_do_minigame_le_o_maior_entre_stack_e_evolucao() -> void:
	var s := partida("dados")
	if s.progressao.is_empty():
		s.progressao = Progressao.criar("autodidata")
	s.stacks["dados"] = 1
	Trabalho.agir(s, "tarefa", 0)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	igual(DesafiosTrabalho.nivel(s, d), 1)
	s.progressao["atributos"]["ia"] = 60
	igual(DesafiosTrabalho.nivel(s, d), 3, "IA 60 ÷ 20")
	s.progressao["atributos"]["ia"] = 100
	igual(DesafiosTrabalho.nivel(s, d), 5)
	s.stacks["dados"] = 4
	s.progressao["atributos"]["ia"] = 20
	igual(DesafiosTrabalho.nivel(s, d), 4, "stack antiga maior continua valendo")
	igual(s.stacks["dados"], 4, "atributo não vira stack")

func test_prazo_resolve_fora_da_tela_e_nao_duplica_tempo() -> void:
	var s := partida()
	Trabalho.agir(s, "tarefa", 0)
	var inicio := s.minuto
	Simulation.avancar_tempo(s, 60)
	igual(s.minuto, inicio + 90)
	igual(s.trabalho["jornada"]["fase"], "quadro")
	igual(s.trabalho["sprint"]["tarefas"][0]["etapa"], "andamento")
	igual(s.trabalho["jornada"]["blocos"], 1)
	Trabalho.atualizar(s)
	igual(s.trabalho["jornada"]["blocos"], 1)

func test_migracao_v9_preserva_desafio_antigo_e_etapas() -> void:
	var s := partida()
	Trabalho.agir(s, "tarefa", 0)
	var d := s.to_dict()
	d["schema_version"] = 9
	d["trabalho"]["jornada"]["desafio"] = {"tarefa": 0, "pergunta": "Antiga", "opcoes": ["Certa", "Errada", "Errada"], "correta": 0, "explicacao": "Legado"}
	var migrado := GameState.from_dict(JSON.parse_string(JSON.stringify(d)))
	igual(migrado.trabalho["sprint"]["tarefas"][0]["etapa"], "andamento")
	Trabalho.agir(migrado, "responder", 0)
	igual(migrado.trabalho["sprint"]["tarefas"][0]["etapa"], "concluida")
	igual(migrado.saldo, s.saldo)

func test_stack_do_contrato_e_candidatura_e_cargo_antigo() -> void:
	var s := partida("mobile")
	igual(DesafiosTrabalho.stack(s), "mobile")
	s.emprego.erase("stack")
	s.emprego["cargo"] = "Analista de BI"
	igual(DesafiosTrabalho.stack(s), "dados")
	s.candidaturas = [{"id": "teste", "stack": "devops"}]
	igual(DesafiosTrabalho.stack(s), "devops")

func test_pipeline_monta_tres_etapas_preserva_fluxo_e_acumula_bug() -> void:
	var s := partida("devops")
	Trabalho.agir(s, "tarefa", 0)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	Trabalho.agir(s, "responder", int(d["correta"]))
	igual(d["passo"], 1)
	igual(d["fluxo"].size(), 1)
	igual(s.trabalho["sprint"]["tarefas"][0]["etapa"], "andamento")
	s = GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	d = s.trabalho["jornada"]["desafio"]
	Trabalho.agir(s, "responder", int(d["parcial"]))
	igual(d["passo"], 2)
	Trabalho.agir(s, "responder", int(d["correta"]))
	igual(s.trabalho["sprint"]["tarefas"][0]["etapa"], "concluida", "etapa parcial na pipeline conclui com bug")
	verdadeiro(s.trabalho["sprint"]["tarefas"][0]["bug"])
	igual(s.trabalho["sprint"]["tarefas"][0]["bugs"], 2)

func test_pode_responder_bloco_ja_iniciado_perto_do_fim() -> void:
	var s := partida()
	s.minuto = 980
	Trabalho.agir(s, "tarefa", 0)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	Simulation.avancar_tempo(s, 40)
	Trabalho.agir(s, "responder", int(d["correta"]))
	igual(s.trabalho["sprint"]["tarefas"][0]["etapa"], "concluida")
	igual(s.minuto, 1070)

func test_tempo_extra_e_poderes_nao_recarregam_ao_salvar() -> void:
	var s := partida()
	s.stacks["back"] = 3
	Trabalho.agir(s, "tarefa", 0)
	Trabalho.agir(s, "poder", 1)
	Trabalho.agir(s, "poder", 2)
	var original: Dictionary = s.trabalho["jornada"]["desafio"].duplicate(true)
	s = GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(s.trabalho["jornada"]["desafio"], original)
	verdadeiro(Trabalho.agir(s, "poder", 1).is_empty())
	Simulation.avancar_tempo(s, 60)
	igual(s.trabalho["jornada"]["fase"], "desafio")
	Simulation.avancar_tempo(s, 30)
	igual(s.trabalho["jornada"]["fase"], "quadro")

func test_novo_dia_limpa_aviso_de_atraso_antigo() -> void:
	var s := partida()
	s.trabalho["aviso"] = "Chegou 320 min atrasado"
	Simulation.dormir(s)
	Trabalho.preparar(s)
	igual(s.trabalho["aviso"], "")
