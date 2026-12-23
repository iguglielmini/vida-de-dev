extends "res://tests/caso_de_teste.gd"


func _partida() -> GameState:
	return Simulation.nova_partida({"origem": "bootcamp"}) # bootcamp: front 2, back 1


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 42
	return r


## Candidata com resposta em exatas 3 horas e sem ghosting, para os testes serem previsíveis.
func _candidatar(s: GameState, vaga_id: String) -> Dictionary:
	ProcessoSeletivo.candidatar(s, Catalogo.vaga(vaga_id), _rng())
	var c := ProcessoSeletivo.situacao(s, vaga_id)
	c["teste_em"] = ProcessoSeletivo.agora(s) + 180
	c["sem_resposta"] = false
	return c


## Leva uma candidatura até a etapa de entrevista (aprovada no dia em que está).
func _ate_entrevista(s: GameState, vaga_id: String) -> Dictionary:
	var c := _candidatar(s, vaga_id)
	Simulation.avancar_tempo(s, 180)
	ProcessoSeletivo.registrar_resultado(s, c["id"], 5)
	Simulation.dormir(s)
	Simulation.avancar_tempo(s, 60)   # 08:00, chega o convite
	return c


func test_nota_minima_por_nivel() -> void:
	igual(ProcessoSeletivo.acertos_necessarios("junior"), 3, "60% de 5")
	igual(ProcessoSeletivo.acertos_necessarios("pleno"), 6, "75% de 8")
	igual(ProcessoSeletivo.acertos_necessarios("senior"), 9, "90% de 10")


func test_teste_chega_tres_horas_depois() -> void:
	var s := _partida()
	_candidatar(s, "kaboom_jr")
	igual(ProcessoSeletivo.situacao(s, "kaboom_jr")["etapa"], "enviada")
	Simulation.avancar_tempo(s, 179)
	igual(s.mensagens.size(), 0, "ainda não chegou")
	var eventos := Simulation.avancar_tempo(s, 1)
	verdadeiro(eventos.has("mensagem_nova"))
	igual(ProcessoSeletivo.situacao(s, "kaboom_jr")["etapa"], "teste")
	igual(s.mensagens[0]["acao"]["tipo"], "teste")
	igual(ProcessoSeletivo.nao_lidas(s), 1)


func test_nao_candidata_duas_vezes() -> void:
	var s := _partida()
	_candidatar(s, "kaboom_jr")
	igual(ProcessoSeletivo.candidatar(s, Catalogo.vaga("kaboom_jr"), _rng()).size(), 0)
	igual(s.candidaturas.size(), 1)


func test_prazo_do_teste_e_de_tres_dias() -> void:
	var s := _partida()
	_candidatar(s, "kaboom_jr")
	Simulation.avancar_tempo(s, 180)       # chegou no dia 1
	Simulation.dormir(s)                   # dia 2
	verdadeiro(Simulation.dormir(s).has("lembrete"), "acorda lembrando do teste")  # dia 3, último dia
	igual(ProcessoSeletivo.situacao(s, "kaboom_jr")["etapa"], "teste")
	Simulation.dormir(s)                   # dia 4, venceu
	igual(ProcessoSeletivo.situacao(s, "kaboom_jr")["etapa"], "expirada")
	verdadeiro(not ProcessoSeletivo.pode_candidatar(s, "kaboom_jr"))


func test_aprovado_e_reprovado() -> void:
	var s := _partida()
	_candidatar(s, "kaboom_jr")
	_candidatar(s, "technorte_jr")
	Simulation.avancar_tempo(s, 180)
	var a := ProcessoSeletivo.situacao(s, "kaboom_jr")
	var b := ProcessoSeletivo.situacao(s, "technorte_jr")
	verdadeiro(ProcessoSeletivo.registrar_resultado(s, a["id"], 3).has("teste_aprovado"))
	verdadeiro(ProcessoSeletivo.registrar_resultado(s, b["id"], 2).has("teste_reprovado"))
	igual(a["etapa"], "aprovada")
	igual(b["etapa"], "reprovada")


func test_refazer_so_depois_de_30_dias() -> void:
	var s := _partida()
	_candidatar(s, "technorte_jr")
	Simulation.avancar_tempo(s, 180)
	ProcessoSeletivo.registrar_resultado(s, ProcessoSeletivo.situacao(s, "technorte_jr")["id"], 0)
	igual(ProcessoSeletivo.dias_para_refazer(s, "technorte_jr"), 30)
	s.dia += 29
	verdadeiro(not ProcessoSeletivo.pode_candidatar(s, "technorte_jr"), "dia 29")
	s.dia += 1
	verdadeiro(ProcessoSeletivo.pode_candidatar(s, "technorte_jr"), "dia 30")


func test_montar_teste_senior() -> void:
	var s := _partida()
	s.stacks["devops"] = 3
	_candidatar(s, "nuvem_sr")
	Simulation.avancar_tempo(s, 180)
	var c := ProcessoSeletivo.situacao(s, "nuvem_sr")
	var t := ProcessoSeletivo.montar_teste(s, c, BancoPerguntas.todas(), _rng())
	igual(t["perguntas"].size(), 10)
	igual(t["necessarios"], 9)
	var ids := {}
	var eliminadas := 0
	for p in t["perguntas"]:
		ids[p["id"]] = true
		verdadeiro(p["correta"] >= 0 and p["correta"] < 4)
		verdadeiro(p["eliminada"] != p["correta"], "nunca elimina a certa")
		if p["eliminada"] >= 0:
			eliminadas += 1
	igual(ids.size(), 10, "sem pergunta repetida")
	igual(eliminadas, 3, "3 pontos de DevOps = 3 ajudas")


func test_teste_junior_so_tem_perguntas_de_junior() -> void:
	var s := _partida()
	_candidatar(s, "kaboom_jr")
	Simulation.avancar_tempo(s, 180)
	var t := ProcessoSeletivo.montar_teste(s, ProcessoSeletivo.situacao(s, "kaboom_jr"), BancoPerguntas.todas(), _rng())
	igual(t["perguntas"].size(), 5)
	for p in t["perguntas"]:
		verdadeiro(str(p["id"]).contains("_junior_"), p["id"])


func test_cansado_tem_menos_tempo() -> void:
	var s := _partida()
	var descansado := ProcessoSeletivo.tempo_por_pergunta(s, "front")
	s.energia = 10
	igual(ProcessoSeletivo.tempo_por_pergunta(s, "front"), descansado - ProcessoSeletivo.PENALIDADE_CANSACO)


func test_save_guarda_candidaturas_e_mensagens() -> void:
	var s := _partida()
	_candidatar(s, "kaboom_jr")
	Simulation.avancar_tempo(s, 180)
	var volta := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(volta.candidaturas.size(), 1)
	igual(volta.mensagens.size(), 1)
	igual(ProcessoSeletivo.situacao(volta, "kaboom_jr")["etapa"], "teste")
	igual(volta.contador_ids, s.contador_ids)


func test_tempo_de_resposta_varia_por_empresa() -> void:
	var s := _partida()
	var vaga := Catalogo.vaga("kaboom_jr").duplicate()
	vaga["ghosting"] = 0.0
	for i in 20:
		vaga["id"] = "v%d" % i
		ProcessoSeletivo.candidatar(s, vaga, _rng())
		var espera: int = ProcessoSeletivo.situacao(s, vaga["id"])["teste_em"] - ProcessoSeletivo.agora(s)
		verdadeiro(espera >= vaga["resposta"][0] and espera <= vaga["resposta"][1], str(espera))


func test_ghosting_some_sem_mensagem() -> void:
	var s := _partida()
	var vaga := Catalogo.vaga("itaqua_jr").duplicate()
	vaga["ghosting"] = 1.0
	ProcessoSeletivo.candidatar(s, vaga, _rng())
	for i in 9:
		Simulation.dormir(s)
	igual(ProcessoSeletivo.situacao(s, "itaqua_jr")["etapa"], "enviada", "dia 10 ainda esperando")
	Simulation.dormir(s)
	igual(ProcessoSeletivo.situacao(s, "itaqua_jr")["etapa"], "sem_resposta")
	igual(s.mensagens.size(), 0, "ninguém avisa nada")
	verdadeiro(ProcessoSeletivo.pode_candidatar(s, "itaqua_jr"), "pode tentar de novo na hora")


func test_convite_chega_na_manha_seguinte() -> void:
	var s := _partida()                    # dia 1, segunda
	var c := _candidatar(s, "kaboom_jr")
	Simulation.avancar_tempo(s, 180)
	ProcessoSeletivo.registrar_resultado(s, c["id"], 5)
	var antes := s.mensagens.size()
	Simulation.dormir(s)                   # dia 2, 07:00
	igual(c["etapa"], "aprovada", "convite só às 8h")
	verdadeiro(Simulation.avancar_tempo(s, 60).has("mensagem_nova"))
	igual(c["etapa"], "entrevista")
	igual(s.mensagens.size(), antes + 1)
	igual(s.mensagens[-1]["acao"]["tipo"], "entrevista")
	igual(c["entrevista_em"], 3 * 1440 + 600, "quarta às 10h")
	igual(ProcessoSeletivo.janela_entrevista(s, c), "cedo")


func test_entrevista_pula_fim_de_semana() -> void:
	var s := _partida()
	s.dia = 5                              # sexta
	var c := _ate_entrevista(s, "kaboom_jr")   # convite no sábado
	igual(c["entrevista_em"], 8 * 1440 + 600, "segunda às 10h")


func test_janela_da_chamada_e_falta() -> void:
	var s := _partida()
	var c := _ate_entrevista(s, "kaboom_jr")   # entrevista quarta (dia 3) às 10h
	verdadeiro(Simulation.dormir(s).has("lembrete"), "acorda lembrando da entrevista")
	Simulation.avancar_tempo(s, 9 * 60 + 44 - s.minuto)
	igual(ProcessoSeletivo.janela_entrevista(s, c), "cedo", "09:44")
	Simulation.avancar_tempo(s, 1)
	igual(ProcessoSeletivo.janela_entrevista(s, c), "aberta", "09:45")
	Simulation.avancar_tempo(s, 75)
	igual(c["etapa"], "entrevista", "11:00 ainda dá")
	Simulation.avancar_tempo(s, 1)
	igual(c["etapa"], "faltou")
	igual(ProcessoSeletivo.dias_para_refazer(s, "kaboom_jr"), 30)


func test_remarcar_so_uma_vez_e_custa_impressao() -> void:
	var s := _partida()
	var c := _ate_entrevista(s, "kaboom_jr")
	var impressao := ProcessoSeletivo.impressao_inicial(s, c)
	verdadeiro(ProcessoSeletivo.remarcar_entrevista(s, c["id"]).has("mensagem_nova"))
	igual(c["entrevista_em"], 4 * 1440 + 600, "quinta às 10h")
	igual(ProcessoSeletivo.impressao_inicial(s, c), impressao - ProcessoSeletivo.PENALIDADE_REMARCOU)
	igual(ProcessoSeletivo.remarcar_entrevista(s, c["id"]).size(), 0, "segunda vez não")


func test_resultado_da_entrevista() -> void:
	var s := _partida()
	var a := _ate_entrevista(s, "kaboom_jr")
	var b := _ate_entrevista(s, "technorte_jr")
	verdadeiro(ProcessoSeletivo.registrar_entrevista(s, a["id"], 60, 20).has("entrevista_aprovada"))
	igual(a["etapa"], "proposta")
	verdadeiro(not ProcessoSeletivo.pode_candidatar(s, "kaboom_jr"))
	verdadeiro(ProcessoSeletivo.registrar_entrevista(s, b["id"], 60, 85).has("entrevista_reprovada"), "nervoso tira 10")
	igual(b["etapa"], "reprovada")


func test_excluir_mensagem() -> void:
	var s := _partida()
	_candidatar(s, "kaboom_jr")
	Simulation.avancar_tempo(s, 180)
	var id: String = s.mensagens[0]["id"]
	verdadeiro(ProcessoSeletivo.excluir_mensagem(s, id))
	igual(s.mensagens.size(), 0)
	verdadeiro(not ProcessoSeletivo.excluir_mensagem(s, id), "já foi")
	igual(ProcessoSeletivo.situacao(s, "kaboom_jr")["etapa"], "teste", "apagar a mensagem não desiste da vaga")


func test_banco_da_entrevista() -> void:
	var r := _rng()
	# Banco comportamental da entrevista V1, guardado para rollback (a V2 usa DialogoEntrevista).
	var lista := BancoPerguntas.sortear_entrevista(5, r)
	igual(lista.size(), 5)
	verdadeiro(str(lista[0]["pergunta"]).begins_with("Pra começar"))
	verdadeiro(str(lista[-1]["pergunta"]).begins_with("Alguma pergunta"))
	for p in lista:
		igual(p["opcoes"].size(), 4)


func test_quem_entrevista_muda() -> void:
	var s := _partida()
	var a := _ate_entrevista(s, "kaboom_jr")
	var b := _ate_entrevista(s, "technorte_jr")
	verdadeiro(a.has("recrutador") and b.has("recrutador"))
	verdadeiro(a["recrutador"] != b["recrutador"], "duas seguidas, pessoas diferentes")
	verdadeiro(str(s.mensagens[-1]["de"]).begins_with(Catalogo.recrutador(b["recrutador"])["nome"]))
	var ids := {}
	for r in Catalogo.RECRUTADORES:
		ids[r["id"]] = true
		verdadeiro(str(r["saudacao"]).contains("%s"), r["id"])
	igual(ids.size(), Catalogo.RECRUTADORES.size(), "ids únicos")
