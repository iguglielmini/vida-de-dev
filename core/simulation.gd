class_name Simulation
extends RefCounted
## Regras que mudam o estado do jogo. Funções puras: recebem o estado, alteram
## e devolvem a lista de eventos para a interface reagir. Nada aqui conhece cenas.

const ENERGIA_AO_ACORDAR := 100
const ENERGIA_SE_APAGOU := 80


static func avancar_tempo(s: GameState, minutos: int) -> Array[String]:
	var eventos: Array[String] = []
	if minutos <= 0 or s.minuto >= GameClock.FIM_DIA:
		return eventos
	s.minuto = mini(s.minuto + minutos, GameClock.FIM_DIA)
	if s.minuto >= GameClock.FIM_DIA:
		eventos.append("fim_do_dia")
	return eventos


static func dormir(s: GameState) -> Array[String]:
	var eventos: Array[String] = []
	var apagou := s.minuto >= GameClock.FIM_DIA
	s.dia += 1
	s.minuto = GameClock.INICIO_DIA
	s.energia = ENERGIA_SE_APAGOU if apagou else ENERGIA_AO_ACORDAR
	if apagou:
		eventos.append("acordou_cansado")
	if s.dia >= s.proximo_aluguel:
		s.saldo -= s.aluguel
		s.proximo_aluguel += GameState.DIAS_ENTRE_ALUGUEIS
		eventos.append("aluguel_cobrado")
	return eventos
