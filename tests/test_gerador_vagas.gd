extends "res://tests/caso_de_teste.gd"


func _partida(semente := 7) -> GameState:
	return Simulation.nova_partida({"origem": "bootcamp", "semente": semente})


func test_partida_comeca_com_vagas() -> void:
	var s := _partida()
	igual(s.vagas.size(), GeradorVagas.VAGAS_NO_PRIMEIRO_DIA)
	igual(GeradorVagas.novas_hoje(s), GeradorVagas.VAGAS_NO_PRIMEIRO_DIA)


func test_mesma_semente_mesmas_vagas() -> void:
	var a := _partida(42)
	var b := _partida(42)
	for i in a.vagas.size():
		igual(a.vagas[i]["empresa"], b.vagas[i]["empresa"])
		igual(a.vagas[i]["cargo"], b.vagas[i]["cargo"])


func test_vaga_tem_tudo_que_o_processo_precisa() -> void:
	var s := _partida()
	for dia in 20:
		Simulation.dormir(s)
	for v in s.vagas:
		for campo in ["id", "empresa", "cargo", "contrato", "nivel", "stack", "salario", "escala", "requisito",
				"resposta", "ghosting", "descricao", "beneficio", "selos", "candidatos", "postada_dia", "expira_dia", "local"]:
			verdadeiro(v.has(campo), "%s sem %s" % [v["id"], campo])
		verdadeiro(GeradorVagas.NOME_NIVEL.has(v["nivel"]))
		verdadeiro(GeradorVagas.TITULOS.has(v["stack"]))
		verdadeiro(int(v["resposta"][0]) <= int(v["resposta"][1]))
		verdadeiro(BancoPerguntas.sortear(BancoPerguntas.todas(), v["stack"], v["nivel"],
			ProcessoSeletivo.PERGUNTAS[v["nivel"]], GeradorVagas.rng_do_dia(s)).size() == ProcessoSeletivo.PERGUNTAS[v["nivel"]],
			"banco tem perguntas para %s %s" % [v["stack"], v["nivel"]])


func test_todo_dia_tem_vaga_nova_e_as_velhas_saem() -> void:
	var s := _partida()
	var primeira: String = s.vagas[0]["id"]
	for dia in 15:
		verdadeiro(Simulation.dormir(s).has("vagas_novas") or s.vagas.size() >= GeradorVagas.MAXIMO_ABERTAS, "dia %d" % s.dia)
		verdadeiro(s.vagas.size() <= GeradorVagas.MAXIMO_ABERTAS)
	for v in s.vagas:
		verdadeiro(v["id"] != primeira, "vaga do dia 1 já expirou")
		verdadeiro(int(v["expira_dia"]) >= s.dia)


func test_vaga_com_processo_em_andamento_nao_some() -> void:
	var s := _partida()
	var v: Dictionary = s.vagas[0]
	ProcessoSeletivo.candidatar(s, v)
	ProcessoSeletivo.situacao(s, v["id"])["sem_resposta"] = false
	ProcessoSeletivo.situacao(s, v["id"])["teste_em"] = 999999999   # RH muito lento
	for dia in 15:
		Simulation.dormir(s)
	verdadeiro(s.vagas.any(func(x): return x["id"] == v["id"]), "continua no feed enquanto o processo anda")


func test_candidatos_so_aumentam() -> void:
	var s := _partida()
	var v: Dictionary = s.vagas[0]
	var antes := int(v["candidatos"])
	Simulation.dormir(s)
	verdadeiro(int(v["candidatos"]) >= antes + GeradorVagas.CANDIDATOS_POR_DIA[0])


func test_save_guarda_o_feed() -> void:
	var s := _partida()
	var volta := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(volta.vagas.size(), s.vagas.size())
	igual(volta.semente, s.semente)
	igual(volta.vagas[0]["empresa"], s.vagas[0]["empresa"])


func test_save_v4_ganha_feed() -> void:
	var s := GameState.from_dict({"schema_version": 4, "dia": 9, "nome": "Ana"})
	igual(s.vagas.size(), Catalogo.VAGAS.size(), "herda as vagas fixas")
	igual(int(s.vagas[0]["expira_dia"]), 16)
	verdadeiro(s.semente != 0)
