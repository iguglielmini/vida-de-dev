extends "res://tests/caso_de_teste.gd"
## Videochamada V3 (ADR 0025): participantes, conteúdo e aparências das reuniões do
## expediente. A interface com entrada real fica em tests/verificar_videochamada_v3.gd.

const V := "res://ui/videochamada_trabalho.gd"


func partida(chefe := "iris") -> GameState:
	var s := Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	s.dia = 8
	s.emprego = {"candidatura": "c1", "empresa": "VendeEx", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1, "chefe": chefe}
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	return s


func test_todo_colega_tem_arte_no_paper_doll() -> void:
	for c in Trabalho.COLEGAS:
		var a := Aparencia.normalizar(c.get("aparencia", {}))
		verdadeiro(CatalogoPaper.combinacao_pronta(a), "%s: %s" % [c["nome"], str(CatalogoPaper.faltas_da_combinacao(a))])


func test_beto_colega_preserva_o_cadastro() -> void:
	var beto: Dictionary = Trabalho.COLEGAS[1]
	igual(beto["nome"], "Beto")
	var a := Aparencia.normalizar(beto["aparencia"])
	igual(a["cabelo"], "curto")
	igual(a["corpo"], "gordo")
	verdadeiro(bool(a["barba"]), "barba")
	igual(a["cor_roupa"], "3fa060")


func test_gestores_com_arte_seguem_no_paper_doll() -> void:
	for id in ["nara", "beto", "iris", "tito"]:
		var a := Aparencia.normalizar(Catalogo.chefe(id)["aparencia"])
		verdadeiro(CatalogoPaper.combinacao_pronta(a), id)
	var tito := Aparencia.normalizar(Catalogo.chefe("tito")["aparencia"])
	igual(tito["cabelo"], "curto")
	igual(tito["cor_cabelo"], "a8a8bc")
	igual(tito["pele"], "e9a070")
	verdadeiro(bool(tito["oculos"]), "óculos do Tito")
	verdadeiro(bool(tito["barba"]), "barba do Tito")


func test_participantes_por_reuniao() -> void:
	var s := partida()
	var video = load(V)
	var esperado := {"onboarding": ["principal", "voce"], "daily": ["principal", "voce", "terceiro"],
		"justificativa": ["principal", "voce"], "interrupcao": ["principal", "voce", "terceiro"]}
	for fase in esperado:
		s.trabalho["jornada"]["fase"] = fase
		var ids: Array = []
		for p in video.participantes_da_fase(s):
			ids.append(p["id"])
		igual(ids, esperado[fase], fase)
	s.trabalho["jornada"]["fase"] = "daily"
	var daily: Array = video.participantes_da_fase(s)
	igual(daily[0]["nome"], "Íris")
	igual(daily[0]["cenario"], "escritorio")
	igual(daily[2]["cenario"], "escritorio")
	igual(daily[1]["nome"], "Você")
	s.trabalho["jornada"]["fase"] = "interrupcao"
	var call: Array = video.participantes_da_fase(s)
	igual(call[0]["nome"], Trabalho.colega(s)["nome"], "colega chama")
	igual(call[2].get("camera", true), false, "gestor escuta com a câmera desligada")


func test_cenario_do_jogador_segue_o_local() -> void:
	var s := partida()
	var video = load(V)
	s.trabalho["jornada"]["fase"] = "daily"
	s.trabalho["jornada"]["local"] = "casa"
	igual(video.participantes_da_fase(s)[1]["cenario"], "quitinete")
	s.trabalho["jornada"]["local"] = "escritorio"
	igual(video.participantes_da_fase(s)[1]["cenario"], "escritorio")


func test_conteudo_preserva_acoes_ordem_e_saida() -> void:
	var s := partida()
	var video = load(V)
	var esperado := {
		"onboarding": ["onboarding", ["Teste do caso corrigido e dos casos afetados", "Um 'confia' do autor", "Não prestar atenção · pular em 5 min"], 2, 30],
		"daily": ["daily", ["Informar progresso e plano do dia", "Pedir ajuda com os impedimentos", "Dizer que está quase pronto sem olhar o ticket"], -1, Trabalho.DURACAO_DAILY],
		"justificativa": ["justificar", ["Assumir o atraso e combinar um plano", "Explicar que o motorista cancelou a corrida", "Culpar o colega: ele não me chamou"], -1, 5],
		"interrupcao": ["interrupcao", ["Ajudar agora · 30 min", "Combinar outro horário · 5 min", "Fingir que caiu a conexão"], 2, 5],
	}
	for fase in esperado:
		s.trabalho["jornada"]["fase"] = fase
		var c: Dictionary = video.conteudo(s)
		igual(c["acao"], esperado[fase][0], fase)
		igual(c["respostas"], esperado[fase][1], fase)
		igual(c["saida"], esperado[fase][2], fase)
		igual(c["minutos"], esperado[fase][3], fase)
		verdadeiro(not str(c["texto"]).is_empty() and not str(c["falante"]).is_empty(), fase)


func test_daily_separa_fala_do_gestor_e_aparte_do_colega() -> void:
	var s := partida()
	s.trabalho["jornada"]["fase"] = "daily"
	s.trabalho["jornada"]["colega"] = 1
	var c: Dictionary = load(V).conteudo(s)
	igual(c["falante"], "Íris")
	verdadeiro(not str(c["texto"]).begins_with("Íris"), "o nome fica no rótulo de quem fala")
	igual(c["aparte"], "Beto: Na minha máquina funciona. Ela aceita visitas.")
