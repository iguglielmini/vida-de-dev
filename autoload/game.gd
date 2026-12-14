extends Node
## Dono do estado da partida em andamento. Faz o relógio andar e salva.
## As cenas só leem Game.state e escutam os sinais.

signal tempo_mudou(state: GameState)
signal evento(nome: String)

var state: GameState
var rodando := false   # o relógio só anda quando uma cena de jogo liga isso

var _minutos_acumulados := 0.0


func novo_jogo() -> void:
	state = GameState.new()
	_minutos_acumulados = 0.0
	salvar()


func continuar() -> bool:
	var dados := SaveSystem.ler()
	if dados.is_empty():
		return false
	state = GameState.from_dict(dados)
	_minutos_acumulados = 0.0
	return true


func salvar() -> void:
	if state != null:
		SaveSystem.escrever(state.to_dict())


func dormir() -> void:
	_emitir(Simulation.dormir(state))
	salvar()
	tempo_mudou.emit(state)


func _process(delta: float) -> void:
	if not rodando or state == null:
		return
	_minutos_acumulados += delta * GameClock.MINUTOS_POR_SEGUNDO
	var minutos := int(_minutos_acumulados)
	if minutos == 0:
		return
	_minutos_acumulados -= minutos
	_emitir(Simulation.avancar_tempo(state, minutos))
	tempo_mudou.emit(state)


func _emitir(eventos: Array[String]) -> void:
	for nome in eventos:
		evento.emit(nome)


func _notification(what: int) -> void:
	# Salva quando o celular manda o app para segundo plano ou quando a janela fecha.
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		salvar()
