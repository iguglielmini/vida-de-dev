extends "res://tests/caso_de_teste.gd"
## Refinamento visual: NPCs do catálogo no Paper Doll, origem 30 vs 32 pontos,
## enquadramento do principal e reuniões obrigatórias. Sem mudar regra de sprint.

func partida() -> GameState:
	var s := Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	s.dia = 8
	s.emprego = {"candidatura": "c1", "empresa": "VendeEx", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1, "chefe": "tito"}
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	return s


func test_catalogo_de_reuniao_tem_paper_doll() -> void:
	for c in Catalogo.CHEFES:
		var a := Aparencia.normalizar(c.get("aparencia", {}))
		verdadeiro(CatalogoPaper.combinacao_pronta(a), "chefe %s: %s" % [c["id"], str(CatalogoPaper.faltas_da_combinacao(a))])
	for c in Trabalho.COLEGAS:
		var a := Aparencia.normalizar(c.get("aparencia", {}))
		verdadeiro(CatalogoPaper.combinacao_pronta(a), "colega %s: %s" % [c["nome"], str(CatalogoPaper.faltas_da_combinacao(a))])
	for c in Catalogo.RECRUTADORES:
		var a := Aparencia.normalizar(c.get("aparencia", {}))
		verdadeiro(CatalogoPaper.combinacao_pronta(a), "recrutador %s: %s" % [c["id"], str(CatalogoPaper.faltas_da_combinacao(a))])


func test_legado_30_mais_parcial_soma_32_nas_colunas() -> void:
	var s := Simulation.nova_partida({"semente": 7, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	s.dia = 8
	s.emprego = {"candidatura": "c1", "empresa": "Legado", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1}
	Trabalho.preparar(s)
	var tarefas: Array = []
	for i in 30:
		tarefas.append({"id": i, "titulo": "Tarefa %d" % i, "etapa": "a_fazer", "tentativas": 0, "variante": 0, "bug": false})
	s.trabalho["sprint"] = {"dias": 10, "decorridos": 0, "tarefas": tarefas, "entregas": 0}
	QuadroSprint.migrar_legado(s)
	var sprint: Dictionary = s.trabalho["sprint"]
	igual(QuadroSprint.indicadores(sprint)["planejados"], 30)
	igual(QuadroSprint.soma_coluna(sprint, 0) + QuadroSprint.soma_coluna(sprint, 1) + QuadroSprint.soma_coluna(sprint, 2), 30)
	s.trabalho["jornada"] = {"dia": s.dia, "fase": "quadro", "local": "casa", "daily": true,
		"pausas": 0, "almoco": false, "blocos": 0, "entregas": 0, "atraso": 0,
		"interrupcao": true, "fechada": false, "colega": 0, "iniciou": true}
	s.minuto = 600
	s.energia = 100
	Trabalho.agir(s, "tarefa", 0)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	Trabalho.agir(s, "responder", int(d["parcial"]))
	sprint = s.trabalho["sprint"]
	var ind := QuadroSprint.indicadores(sprint)
	igual(ind["planejados"], 30, "backlog legado continua 30")
	igual(ind["retrabalho"], 2, "parcial abre 2 pontos de retrabalho")
	igual(QuadroSprint.soma_coluna(sprint, 0) + QuadroSprint.soma_coluna(sprint, 1) + QuadroSprint.soma_coluna(sprint, 2), 32)
	igual(int(ind["esforco"]), 32)


func test_sprint_nova_continua_com_21() -> void:
	var s := partida()
	igual(QuadroSprint.indicadores(s.trabalho["sprint"])["planejados"], QuadroSprint.CAPACIDADE)
	igual(QuadroSprint.CAPACIDADE, 21)


func test_enquadramento_aproxima_so_o_principal() -> void:
	var video = load("res://ui/videochamada_trabalho.gd")
	igual(video.escala_do_quadro("principal", 156.0), 2)
	igual(video.escala_do_quadro("voce", 108.0), 1)
	igual(video.escala_do_quadro("terceiro", 108.0), 1)


func test_reuniao_obrigatoria_nao_tem_saida() -> void:
	var s := partida()
	var video = load("res://ui/videochamada_trabalho.gd")
	s.trabalho["jornada"]["fase"] = "daily"
	igual(video.conteudo(s)["saida"], -1)
	s.trabalho["jornada"]["fase"] = "justificativa"
	igual(video.conteudo(s)["saida"], -1)
	s.trabalho["jornada"]["fase"] = "onboarding"
	igual(video.conteudo(s)["saida"], 2)
	s.trabalho["jornada"]["fase"] = "interrupcao"
	igual(video.conteudo(s)["saida"], 2)
