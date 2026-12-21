class_name NavegacaoPisoMoradia
extends RefCounted
## Planeja pontos válidos no piso do palco. Não desloca o ator.
## O percurso continua em MotorRotaPetV2.

const CELULA := 4.0
var limites: Rect2
var bloqueios: Array[Rect2] = []
var margem: Vector2


func _init(piso: Rect2 = Rect2(75, 288, 737, 68), obstaculos: Array[Rect2] = [], raio: Vector2 = Vector2(17, 5)) -> void:
	limites = piso
	bloqueios = obstaculos.duplicate()
	margem = raio


func expandido(r: Rect2) -> Rect2:
	return Rect2(r.position - margem, r.size + margem * 2.0)


func livre(p: Vector2, dinamicos: Array[Rect2] = []) -> bool:
	if not limites.has_point(p):
		return false
	for r in bloqueios + dinamicos:
		if expandido(r).grow(0.01).has_point(p):
			return false
	return true


func trecho_livre(a: Vector2, b: Vector2, dinamicos: Array[Rect2] = []) -> bool:
	# 8 amostras por pixel: 2/px deixava passar um raspão nas caixas da porta.
	var n := maxi(1, ceili(a.distance_to(b) * 8.0))
	for k in n + 1:
		if not livre(a.lerp(b, float(k) / float(n)), dinamicos):
			return false
	return true


func ponto_livre_proximo(p: Vector2, dinamicos: Array[Rect2] = []) -> Vector2:
	if livre(p, dinamicos):
		return p
	var melhor := p
	var dist := INF
	var passo := CELULA
	for y in range(-8, 9):
		for x in range(-12, 13):
			var cand := p + Vector2(float(x) * passo, float(y) * passo)
			if not livre(cand, dinamicos):
				continue
			var d := p.distance_squared_to(cand)
			if d < dist:
				dist = d
				melhor = cand
	return melhor


func rota(inicio: Vector2, destino: Vector2, dinamicos: Array[Rect2] = []) -> PackedVector2Array:
	if not livre(inicio, dinamicos) or not livre(destino, dinamicos):
		return PackedVector2Array()
	if trecho_livre(inicio, destino, dinamicos):
		return PackedVector2Array([destino])
	var grid := AStarGrid2D.new()
	var dimensao := Vector2i(ceili(limites.size.x / CELULA), ceili(limites.size.y / CELULA))
	grid.region = Rect2i(Vector2i.ZERO, dimensao)
	grid.cell_size = Vector2(CELULA, CELULA)
	grid.offset = limites.position
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for y in dimensao.y:
		for x in dimensao.x:
			var id := Vector2i(x, y)
			if not livre(grid.get_point_position(id), dinamicos):
				grid.set_point_solid(id)
	var ini := _vizinho(grid, inicio, dinamicos)
	var fim := _vizinho(grid, destino, dinamicos)
	if ini.x < 0 or fim.x < 0:
		return PackedVector2Array()
	var caminho := grid.get_point_path(ini, fim)
	if caminho.is_empty():
		return PackedVector2Array()
	caminho.append(destino)
	var result := PackedVector2Array()
	var atual := inicio
	var i := 0
	while i < caminho.size():
		var j := caminho.size() - 1
		while j >= i and not trecho_livre(atual, caminho[j], dinamicos):
			j -= 1
		if j < i:
			return PackedVector2Array()
		if atual.distance_to(caminho[j]) > 0.01:
			result.append(caminho[j])
		atual = caminho[j]
		i = j + 1
	return result


func _vizinho(grid: AStarGrid2D, p: Vector2, dinamicos: Array[Rect2]) -> Vector2i:
	var c := Vector2i((p - limites.position) / CELULA)
	var melhor := Vector2i(-1, -1)
	var dist := INF
	for y in range(c.y - 3, c.y + 4):
		for x in range(c.x - 3, c.x + 4):
			var id := Vector2i(x, y)
			if not grid.region.has_point(id) or grid.is_point_solid(id):
				continue
			var v := grid.get_point_position(id)
			var d := p.distance_squared_to(v)
			if d < dist and trecho_livre(p, v, dinamicos):
				melhor = id
				dist = d
	return melhor
