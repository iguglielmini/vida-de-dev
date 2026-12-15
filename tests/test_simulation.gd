extends "res://tests/caso_de_teste.gd"


func test_relogio_para_no_fim_do_dia() -> void:
	var s := GameState.new()
	Banco.atualizar(s)
	s.minuto = GameClock.FIM_DIA - 10
	igual(Simulation.avancar_tempo(s, 5), [] as Array[String])
	var eventos := Simulation.avancar_tempo(s, 30)
	igual(s.minuto, GameClock.FIM_DIA)
	verdadeiro(eventos.has("fim_do_dia"))
	igual(Simulation.avancar_tempo(s, 30).size(), 0, "depois do fim não anda mais")


func test_dormir_cedo_recupera_tudo() -> void:
	var s := GameState.new()
	s.energia = 30
	Simulation.dormir(s)
	igual(s.dia, 2)
	igual(s.minuto, GameClock.INICIO_DIA)
	igual(s.energia, Simulation.ENERGIA_AO_ACORDAR)


func test_apagar_de_sono_cansa() -> void:
	var s := GameState.new()
	s.minuto = GameClock.FIM_DIA
	var eventos := Simulation.dormir(s)
	igual(s.energia, Simulation.ENERGIA_SE_APAGOU)
	verdadeiro(eventos.has("acordou_cansado"))


## Desde o Banco, contas não são descontadas sozinhas: viram contas a pagar no app.
func test_aluguel_vira_conta_a_pagar() -> void:
	var s := GameState.new()
	s.dia = 29
	var saldo := s.saldo
	Simulation.dormir(s)
	igual(s.dia, 30)
	igual(s.saldo, saldo, "dormir não desconta nada")
	var aluguel := Banco.conta(s, "aluguel:30")
	verdadeiro(not aluguel.is_empty(), "conta do aluguel emitida")
	verdadeiro(not aluguel["paga"])
	igual(int(aluguel["valor"]), s.aluguel)
	verdadeiro(Banco.pagar_conta(s, "aluguel:30").has("conta_paga"))
	igual(s.saldo, saldo - s.aluguel)
	igual(Banco.pagar_conta(s, "aluguel:30").size(), 0, "não paga duas vezes")
	Simulation.dormir(s)
	igual(s.proximo_aluguel, 60, "o ciclo seguinte começa depois do vencimento")
	verdadeiro(not Banco.conta(s, "aluguel:60").is_empty())


func test_nova_partida_usa_as_escolhas() -> void:
	var s := Simulation.nova_partida({
		"personagem": {"nome": "  Ítalo  ", "sexo": "m", "oculos": true},
		"pet": {"tipo": "gato", "raca": "laranja", "nome": "Bug"},
		"origem": "faculdade",
		"regiao_grupo": "brasil",
		"regiao_lugar": "São Paulo",
	})
	igual(s.nome, "Ítalo", "nome sem espaços")
	igual(s.personagem["oculos"], true)
	igual(s.personagem["cabelo"], "baguncado", "campo não escolhido usa o padrão")
	igual(s.pet["raca"], "laranja")
	igual(s.aluguel, 146000)
	igual(s.saldo, Catalogo.saldo_inicial(146000))
	igual(s.stacks["back"], 2)
	igual(s.dividas.size(), 1)
	igual(s.dividas[0]["restantes"], 24)


func test_nome_vazio_vira_dev() -> void:
	igual(Simulation.nova_partida({"personagem": {"nome": "   "}}).nome, "Dev")


func test_autodidata_comeca_sem_divida() -> void:
	igual(Simulation.nova_partida({"origem": "autodidata"}).dividas.size(), 0)


func test_contas_do_mes_tem_aluguel_e_parcela() -> void:
	var s := Simulation.nova_partida({"origem": "bootcamp"})
	var saldo := s.saldo
	Simulation.dormir(s)
	igual(Banco.total_em_aberto(s), Simulation.total_contas_do_mes(s))
	igual(Simulation.total_contas_do_mes(s), s.aluguel + int(s.dividas[0]["parcela"]))
	for c in Banco.contas_abertas(s):
		Banco.pagar_conta(s, c["id"])
	igual(s.saldo, saldo - Simulation.total_contas_do_mes(s))
	igual(s.dividas[0]["restantes"], 11, "pagar a parcela abate uma")


## A conta do ciclo já emitida continua; o que muda é o ciclo seguinte não ter parcela.
func test_divida_quitada_nao_gera_parcela() -> void:
	var s := Simulation.nova_partida({"origem": "bootcamp"})
	s.dividas[0]["restantes"] = 1
	Simulation.dormir(s)
	for c in Banco.contas_abertas(s):
		Banco.pagar_conta(s, c["id"])
	igual(s.dividas[0]["restantes"], 0, "última parcela paga")
	s.dia = 30
	Simulation.dormir(s)
	igual(Banco.total_em_aberto(s), s.aluguel, "no mês seguinte só vem o aluguel")
