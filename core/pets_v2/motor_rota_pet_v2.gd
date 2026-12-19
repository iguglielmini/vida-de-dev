class_name MotorRotaPetV2
extends RefCounted
## Helper opcional: percorre rota de pontos JÁ validados pela cena real.
## Não planeja caminho, não atravessa paredes, não teleporta. Não deve
## substituir NavigationAgent2D/colisões já existentes no projeto.
signal chegou(token: int)
var _pontos := PackedVector2Array()
var _indice := 0
var _token := 0
var _velocidade := 48.0

func iniciar(token: int, pontos: PackedVector2Array, velocidade: float = 48.0) -> bool:
	cancelar()
	if token <= 0 or pontos.is_empty() or not is_finite(velocidade) or velocidade <= 0.0:
		return false
	for p in pontos:
		if not p.is_finite():
			return false
	_pontos = pontos.duplicate()
	_indice = 0
	_token = token
	_velocidade = velocidade
	return true

func avancar(posicao: Vector2, delta: float, pausado := false) -> Vector2:
	if _token == 0 or pausado or not is_finite(delta) or delta <= 0.0:
		return posicao
	var restante := _velocidade * minf(delta,0.5)
	while _indice < _pontos.size():
		var alvo := _pontos[_indice]
		var distancia := posicao.distance_to(alvo)
		if distancia > restante:
			return posicao.move_toward(alvo,restante)
		posicao = alvo
		restante -= distancia
		_indice += 1
		if _indice == _pontos.size():
			var t := _token
			cancelar()
			chegou.emit(t)
			return posicao
		if restante <= 0.0:
			break
	return posicao

func cancelar() -> void:
	_pontos.clear()
	_indice = 0
	_token = 0

func em_rota() -> bool:
	return _token != 0
