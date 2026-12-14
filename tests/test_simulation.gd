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
