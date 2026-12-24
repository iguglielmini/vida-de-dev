extends "res://tests/caso_de_teste.gd"
## Expediente V2, lote 2 (ADR 0025): sprint de 10 dias úteis, Fibonacci, bugs 0/2/10.

func partida(area: String = "back", nivel: String = "pleno") -> GameState:
	var s := Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	s.dia = 8 # Segunda-feira sem feriado.
	s.candidaturas = [{"id": "c1", "vaga": "v-teste", "empresa": "Firma do Café", "cargo": "Dev", "stack": area, "nivel": nivel, "etapa": "contratada", "dia_resultado": 1}]
	s.emprego = {"candidatura": "c1", "empresa": "Firma do Café", "stack": area, "contrato": "PJ remoto", "inicio_dia": 1}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	Trabalho.preparar(s)
	return s

func iniciar(s: GameState) -> void:
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.agir(s, "entrar_daily")
	Trabalho.agir(s, "daily", 0)

func errada(d: Dictionary) -> int:
	for i in d["opcoes"].size():
		if i != int(d["correta"]) and i != int(d["parcial"]):
			return i
	return -1

func responder(s: GameState, id: int, tipo: String) -> void:
	s.trabalho["jornada"]["fase"] = "quadro"
	s.minuto = 600
	s.energia = 100
	Trabalho.agir(s, "tarefa", id)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	var valor := int(d["correta"]) if tipo == "correta" else (int(d["parcial"]) if tipo == "parcial" else errada(d))
	if d.get("tipo", "") == "pipeline":
		for passo in 2:
			Trabalho.agir(s, "responder", int(d["correta"]))
	Trabalho.agir(s, "responder", valor)

func test_sprint_nova_tem_10_dias_e_pontos_que_fecham() -> void:
	var s := partida()
	var sprint: Dictionary = s.trabalho["sprint"]
	igual(sprint["versao"], 2)
	igual(sprint["dias"], 10)
	var total := 0
	for f in sprint["features"]:
		verdadeiro(QuadroSprint.FIBONACCI.has(int(f["pontos"])), "feature em Fibonacci")
		total += int(f["pontos"])
		var soma := 0
		for c in sprint["tarefas"]:
			if c["feature"] == f["id"]:
				soma += int(c["pontos"])
				verdadeiro(QuadroSprint.FIBONACCI.has(int(c["pontos"])), "atividade em Fibonacci")
		igual(soma, int(f["pontos"]), "atividades somam a feature " + str(f["id"]))
		verdadeiro(int(f["prazo_dia"]) >= int(f["inicio_dia"]))
	igual(total, QuadroSprint.CAPACIDADE)

func test_tabela_fibonacci_aprovada() -> void:
	igual(QuadroSprint.ESTIMATIVA, {1: "4 h", 2: "1 dia", 3: "2 dias", 5: "3 dias", 8: "4 dias", 13: "5 dias", 21: "1 sprint"})
	for pontos in QuadroSprint.DIVISOES:
		var soma := 0
		for p in QuadroSprint.DIVISOES[pontos]:
			soma += int(p)
		igual(soma, int(pontos))

func test_correta_conclui_sem_bug() -> void:
	var s := partida()
	iniciar(s)
	var antes := int(s.trabalho["sprint"]["tarefas"].size())
	responder(s, 1, "correta")
	var c: Dictionary = s.trabalho["sprint"]["tarefas"][1]
	igual(c["etapa"], "concluida")
	igual(c["bugs"], 0)
	igual(s.trabalho["sprint"]["tarefas"].size(), antes)
	igual(s.trabalho["sprint"]["entregas"], 1)

func test_errada_nao_conclui_e_abre_dez_bugs_sem_mudar_estimativa() -> void:
	var s := partida()
	iniciar(s)
	var antes := QuadroSprint.indicadores(s.trabalho["sprint"])
	var pontos := int(s.trabalho["sprint"]["tarefas"][1]["pontos"])
	responder(s, 1, "errada")
	var c: Dictionary = s.trabalho["sprint"]["tarefas"][1]
	igual(c["etapa"], "andamento")
	igual(c["bugs"], 10)
	igual(c["pontos"], pontos, "estimativa original não muda")
	var bug: Dictionary = s.trabalho["sprint"]["tarefas"][-1]
	igual(bug["tipo"], "bug")
	igual(bug["pontos"], 10)
	igual(bug["origem"], 1)
	var depois := QuadroSprint.indicadores(s.trabalho["sprint"])
	igual(depois["planejados"], antes["planejados"])
	igual(depois["retrabalho"], 10)
	igual(depois["esforco"], int(antes["planejados"]) + 10)
	igual(s.trabalho["sprint"]["entregas"], 0)

func test_card_de_bug_segue_a_mesma_regra() -> void:
	var s := partida()
	iniciar(s)
	responder(s, 1, "parcial")
	var id_bug := int(s.trabalho["sprint"]["tarefas"].size()) - 1
	igual(s.trabalho["sprint"]["tarefas"][id_bug]["pontos"], 2)
	responder(s, id_bug, "parcial")
	igual(s.trabalho["sprint"]["tarefas"][id_bug]["etapa"], "concluida")
	var novo: Dictionary = s.trabalho["sprint"]["tarefas"][-1]
	igual(novo["tipo"], "bug")
	igual(novo["pontos"], 2)
	igual(novo["origem"], id_bug)
	responder(s, int(novo["id"]), "errada")
	igual(s.trabalho["sprint"]["tarefas"][-1]["pontos"], 10)

func test_indicadores_somam_colunas() -> void:
	var s := partida()
	iniciar(s)
	responder(s, 0, "correta")
	responder(s, 1, "errada")
	var sprint: Dictionary = s.trabalho["sprint"]
	var ind := QuadroSprint.indicadores(sprint)
	igual(QuadroSprint.soma_coluna(sprint, 0) + QuadroSprint.soma_coluna(sprint, 1) + QuadroSprint.soma_coluna(sprint, 2), int(ind["esforco"]))
	igual(QuadroSprint.soma_coluna(sprint, 2), int(ind["concluidos"]))
	igual(int(ind["restantes"]), int(ind["esforco"]) - int(ind["concluidos"]))

func test_sprint_antiga_termina_como_esta_sem_bug_retroativo() -> void:
	var s := partida()
	s.trabalho["sprint"] = {"dias": 12, "decorridos": 3, "entregas": 2, "tarefas": [
		{"id": 0, "desafio": 0, "variante": 0, "bug": true, "titulo": "A", "etapa": "revisao", "tentativas": 1},
		{"id": 1, "desafio": 1, "variante": 1, "bug": false, "titulo": "B", "etapa": "concluida", "tentativas": 2},
		{"id": 2, "desafio": 2, "variante": 2, "bug": false, "titulo": "C", "etapa": "a_fazer", "tentativas": 0}]}
	Trabalho.atualizar(s)
	var sprint: Dictionary = s.trabalho["sprint"]
	igual(sprint["versao"], 2)
	igual(sprint["dias"], 12)
	igual(sprint["decorridos"], 3)
	igual(sprint["tarefas"].size(), 3)
	igual(sprint["tarefas"][0]["etapa"], "andamento")
	igual(sprint["tarefas"][1]["etapa"], "concluida")
	for c in sprint["tarefas"]:
		igual(c["pontos"], 1)
		igual(c["tipo"], "atividade")
		igual(c["bugs"], 0)

func test_save_preserva_quadro_v2() -> void:
	var s := partida()
	iniciar(s)
	responder(s, 1, "errada")
	var copia := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(copia.trabalho["sprint"], s.trabalho["sprint"])
	igual(QuadroSprint.indicadores(copia.trabalho["sprint"]), QuadroSprint.indicadores(s.trabalho["sprint"]))

func test_desafio_novo_vem_da_stack_e_senioridade() -> void:
	for area in ["front", "back", "mobile", "devops", "dados"]:
		for nivel in QuadroSprint.NIVEIS:
			var s := partida(area, nivel)
			igual(QuadroSprint.nivel_do_emprego(s), nivel)
			var d := QuadroSprint.criar_desafio(s, 1)
			igual(d["nivel"], nivel)
			igual(d["stack"], area)
			igual(d["opcoes"].size(), 4)
			verdadeiro(d["correta"] != d["parcial"])
			var ids: Array = []
			for item in QuadroSprint.dados()[area][nivel]:
				ids.append(item["id"])
			verdadeiro(ids.has(d["item"]), "desafio do pool %s/%s" % [area, nivel])

func test_catalogo_tem_tres_por_stack_e_nivel() -> void:
	var dados := QuadroSprint.dados()
	for area in ["front", "back", "mobile", "devops", "dados"]:
		for nivel in QuadroSprint.NIVEIS:
			verdadeiro(dados[area][nivel].size() >= 3, "%s/%s" % [area, nivel])
			for item in dados[area][nivel]:
				igual(item["opcoes"].size(), 4)
				var unicas := {}
				for o in item["opcoes"]:
					unicas[o] = true
				igual(unicas.size(), 4, "alternativas distintas: " + str(item["id"]))

func test_fim_da_sprint_leva_pendencias_e_revisa_por_pontos() -> void:
	var s := partida()
	var tarefas := int(s.trabalho["sprint"]["tarefas"].size())
	for i in 23:
		if int(s.trabalho["sprint_numero"]) > 1:
			break
		Simulation.dormir(s)
	igual(s.trabalho["sprint_numero"], 2)
	verdadeiro(str(s.trabalho["resumo"]).contains("pontos"))
	igual(s.trabalho["sprint"]["versao"], 2)
	igual(s.trabalho["sprint"]["tarefas"].size(), tarefas, "nada concluído: todas as pendências voltam")
	igual(QuadroSprint.indicadores(s.trabalho["sprint"])["planejados"], QuadroSprint.CAPACIDADE)
