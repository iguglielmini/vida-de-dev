extends "res://tests/caso_de_teste.gd"


func test_relogio_para_no_fim_do_dia() -> void:
	var s := GameState.new()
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


func test_aluguel_a_cada_30_dias() -> void:
	var s := GameState.new()
	s.dia = 29
	var saldo := s.saldo
	var eventos := Simulation.dormir(s)
	igual(s.dia, 30)
	igual(s.saldo, saldo - s.aluguel)
	igual(s.proximo_aluguel, 60)
	verdadeiro(eventos.has("aluguel_cobrado"))
	eventos = Simulation.dormir(s)
	verdadeiro(not eventos.has("aluguel_cobrado"), "não cobra de novo no dia 31")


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


func test_contas_do_mes_cobram_aluguel_e_parcela() -> void:
	var s := Simulation.nova_partida({"origem": "bootcamp"})
	var saldo := s.saldo
	igual(Simulation.total_contas_do_mes(s), 65000 + 25000)
	s.dia = 29
	var eventos := Simulation.dormir(s)
	igual(s.saldo, saldo - 90000)
	igual(s.dividas[0]["restantes"], 11)
	verdadeiro(eventos.has("parcela_cobrada"))


func test_divida_quitada_para_de_cobrar() -> void:
	var s := Simulation.nova_partida({"origem": "bootcamp"})
	s.dividas[0]["restantes"] = 0
	var saldo := s.saldo
	Simulation.cobrar_contas_do_mes(s)
	igual(s.saldo, saldo - s.aluguel)
