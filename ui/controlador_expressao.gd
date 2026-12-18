class_name ControladorExpressao
extends RefCounted
## Estado emocional de um personagem. A aparência permanente não é alterada.
## A base vem dos atributos ou do papel. Um evento segura o rosto até acabar.
## Piscar e falar trocam só o quadro da cabeça atual. Não entram no save.

var _base := "neutro"
var _forcada := ""
var _restante := 0.0
var _rng := RandomNumberGenerator.new()
var _fator := 1.0
var _quadro := "base"
var _passo := 0.0
var _espera := 3.0
var _falando := false
var _piscando := false
var _limite_fala := -1.0
var _indice_fala := 0
var _indice_piscar := 0
var _rng_ar := RandomNumberGenerator.new()
var _ar_ativa := true
var _ar_quadro := "base"
var _ar_passo := 1.4
var _ar_indice := 0
var _ar_fator := 1.0
var _ar_fase := 0.0
var _ar_fase_pendente := true


func _init() -> void:
	_rng.randomize()
	_fator = _rng.randf_range(0.88, 1.12)
	_sortear_espera()
	_rng_ar.randomize()
	_ar_fator = _rng_ar.randf_range(0.92, 1.08)
	_ar_fase = _rng_ar.randf() * _ciclo_respiracao()
	_aplicar_quadro_respiracao(0)


func expressao_atual() -> String:
	return _forcada if _forcada != "" else _base


func quadro_rosto() -> String:
	return _quadro


func esta_falando() -> bool:
	return _falando


func esta_piscando() -> bool:
	return _piscando


func espera_do_piscar() -> float:
	return _espera


## Segura a expressão até resetar_expressao. O quadro em curso vale para o rosto novo.
func definir_expressao(id: String) -> bool:
	var antes := expressao_atual()
	_forcada = Expressoes.para_visual(id)
	_restante = 0.0
	return expressao_atual() != antes


func resetar_expressao() -> bool:
	var antes := expressao_atual()
	_forcada = ""
	_restante = 0.0
	return expressao_atual() != antes


## Duração em segundos reais. Ao terminar, volta à base.
func tocar_expressao(id: String, duracao: float) -> bool:
	if duracao <= 0.0:
		return definir_expressao(id)
	var antes := expressao_atual()
	_forcada = Expressoes.para_visual(id)
	_restante = duracao
	return expressao_atual() != antes


## Expressão de repouso. Não interrompe um evento em andamento.
func definir_base(id: String) -> bool:
	var antes := expressao_atual()
	_base = Expressoes.para_visual(id)
	return expressao_atual() != antes


## Devolve verdadeiro só no instante em que a emoção muda.
func avancar(delta: float) -> bool:
	if _forcada == "" or _restante <= 0.0:
		return false
	_restante -= delta
	if _restante > 0.0:
		return false
	var antes := _forcada
	_forcada = ""
	_restante = 0.0
	return expressao_atual() != antes


## Um relógio só. Chamar de novo não empilha outro ciclo.
func comecar_fala(duracao: float = -1.0) -> bool:
	var nova := not _falando
	_falando = true
	_limite_fala = duracao
	if nova and not _piscando:
		_indice_fala = 0
		_aplicar_fala()
		return true
	return nova


## Volta já para a expressão de agora. Um piscar em curso termina e não retoma a fala.
func parar_fala() -> bool:
	if not _falando:
		return false
	_falando = false
	_limite_fala = -1.0
	_indice_fala = 0
	if _piscando:
		return false
	var mudou := _quadro != "base"
	_quadro = "base"
	_passo = 0.0
	return mudou


func disparar_piscar() -> bool:
	if _piscando:
		return false
	_iniciar_piscar()
	return _piscando


func parar_animacao() -> void:
	_falando = false
	_piscando = false
	_limite_fala = -1.0
	_indice_fala = 0
	_indice_piscar = 0
	_quadro = "base"
	_passo = 0.0
	_sortear_espera()


## Testes usam a mesma sequência, com ritmo fixo e intervalos diferentes por semente.
func definir_semente(semente: int) -> void:
	_rng.seed = semente
	_fator = 1.0
	_falando = false
	_piscando = false
	_limite_fala = -1.0
	_indice_fala = 0
	_indice_piscar = 0
	_quadro = "base"
	_passo = 0.0
	_sortear_espera()


## Devolve verdadeiro só quando o quadro visível da cabeça muda.
func avancar_rosto(delta: float) -> bool:
	if delta <= 0.0:
		return false
	var antes := _quadro
	if _falando and _limite_fala >= 0.0:
		_limite_fala -= delta
		if _limite_fala <= 0.0:
			parar_fala()
	if not _piscando:
		_espera -= delta
		if _espera <= 0.0:
			_iniciar_piscar()
			return _quadro != antes
	if _piscando:
		_consumir_piscar(delta)
	elif _falando:
		_consumir_fala(delta)
	return _quadro != antes


func _sortear_espera() -> void:
	var faixa := Vector2(2500, 5500)
	var lido: Variant = _catalogo("intervalo_piscar")
	if lido is Vector2:
		faixa = lido
	_espera = _rng.randf_range(faixa.x / 1000.0, faixa.y / 1000.0)


## O nome global some durante o reload do editor e a chamada direta vira erro.
func _catalogo(metodo: String, argumentos: Array = []) -> Variant:
	var script: GDScript = load("res://core/catalogo_paper.gd")
	if script == null or not script.has_method(metodo):
		return null
	return script.callv(metodo, argumentos)


func _iniciar_piscar() -> void:
	_piscando = true
	_indice_piscar = 0
	if not _aplicar_piscar():
		_piscando = false
		_sortear_espera()


func _aplicar_piscar() -> bool:
	var seq := _sequencia_rosto("piscar")
	if _indice_piscar < 0 or _indice_piscar >= seq.size():
		return false
	var item = seq[_indice_piscar]
	if not item is Dictionary:
		return false
	var passo: Dictionary = item
	var ms := int(passo.get("ms", 0))
	var frame := str(passo.get("frame", "base"))
	if ms <= 0 or frame == "base":
		return false
	_quadro = frame
	_passo = float(ms) * _fator / 1000.0
	return true


func _aplicar_fala() -> void:
	var seq := _sequencia_rosto("fala")
	if seq.is_empty():
		_quadro = "base"
		_passo = 0.08
		return
	_indice_fala = posmod(_indice_fala, seq.size())
	var item = seq[_indice_fala]
	if not item is Dictionary:
		_quadro = "base"
		_passo = 0.08
		return
	var passo: Dictionary = item
	_quadro = str(passo.get("frame", "base"))
	_passo = maxf(0.04, float(passo.get("ms", 80)) * _fator / 1000.0)


func _consumir_piscar(delta: float) -> void:
	_passo -= delta
	var guardas := 0
	while _piscando and _passo <= 0.0 and guardas < 8:
		guardas += 1
		var sobra := -_passo
		_indice_piscar += 1
		if not _aplicar_piscar():
			_piscando = false
			_sortear_espera()
			if _falando:
				_aplicar_fala()
			else:
				_quadro = "base"
				_passo = 0.0
			return
		_passo -= sobra


func _consumir_fala(delta: float) -> void:
	_passo -= delta
	var guardas := 0
	while _falando and not _piscando and _passo <= 0.0 and guardas < 8:
		guardas += 1
		var sobra := -_passo
		_indice_fala += 1
		_aplicar_fala()
		_passo -= sobra


func quadro_respiracao() -> String:
	return _ar_quadro


func respirando() -> bool:
	return _ar_ativa


func passo_respiracao() -> float:
	return _ar_passo


## O ciclo continua de onde parou. Não mexe no piscar nem na fala.
func iniciar_respiracao() -> bool:
	var nova := not _ar_ativa
	_ar_ativa = true
	if nova:
		_aplicar_quadro_respiracao(_ar_indice)
	return nova


func parar_respiracao() -> bool:
	var mudou := _ar_ativa or _ar_quadro != "base"
	_ar_ativa = false
	_ar_quadro = "base"
	_ar_indice = 0
	_ar_fase_pendente = false
	_aplicar_quadro_respiracao(0)
	return mudou


## Congela num estado para o laboratório ver o quadro, sem reiniciar o rosto.
func exibir_respiracao(estado: String) -> bool:
	var quadro := "inspirar" if estado == "inspirar" else "base"
	var mudou := _ar_quadro != quadro or _ar_ativa
	_ar_ativa = false
	_ar_fase_pendente = false
	_ar_quadro = quadro
	_ar_indice = _indice_do_quadro(quadro)
	_aplicar_quadro_respiracao(_ar_indice)
	return mudou


## Ritmo fixo e fase zero. Os testes não dependem do acaso.
func preparar_respiracao() -> void:
	_ar_fator = 1.0
	_ar_fase = 0.0
	_ar_fase_pendente = false
	_ar_ativa = true
	_ar_indice = 0
	_aplicar_quadro_respiracao(0)


func definir_fase_respiracao(semente: int) -> void:
	_rng_ar.seed = semente
	_ar_fator = 1.0
	_ar_fase = _rng_ar.randf() * _ciclo_respiracao()
	_ar_fase_pendente = true
	_ar_ativa = true
	_ar_indice = 0
	_aplicar_quadro_respiracao(0)


func avancar_respiracao(delta: float) -> bool:
	if not _ar_ativa or delta <= 0.0:
		return false
	var antes := _ar_quadro
	var gasto := delta
	if _ar_fase_pendente:
		_ar_fase_pendente = false
		gasto += _ar_fase
	_consumir_respiracao(gasto)
	return _ar_quadro != antes


func _sequencia_rosto(modo: String) -> Array:
	var lido: Variant = _catalogo("sequencia_rosto", [modo])
	return lido if lido is Array else []


func _sequencia_respiracao() -> Array:
	var lido: Variant = _catalogo("sequencia_respiracao")
	return lido if lido is Array else []


func _ciclo_respiracao() -> float:
	var total := 0.0
	for item in _sequencia_respiracao():
		if item is Dictionary:
			total += float(item.get("ms", 0)) / 1000.0
	return maxf(total, 0.1)


func _indice_do_quadro(quadro: String) -> int:
	var seq := _sequencia_respiracao()
	for i in seq.size():
		var item = seq[i]
		if item is Dictionary and str(item.get("frame", "")) == quadro:
			return i
	return 0


func _aplicar_quadro_respiracao(indice: int) -> void:
	var seq := _sequencia_respiracao()
	if seq.is_empty():
		_ar_quadro = "base"
		_ar_passo = 1.4
		return
	_ar_indice = posmod(indice, seq.size())
	var item = seq[_ar_indice]
	if not item is Dictionary:
		_ar_quadro = "base"
		_ar_passo = 1.4
		return
	var passo: Dictionary = item
	_ar_quadro = str(passo.get("frame", "base"))
	_ar_passo = maxf(0.05, float(passo.get("ms", 1400)) * _ar_fator / 1000.0)


func _consumir_respiracao(tempo: float) -> void:
	_ar_passo -= tempo
	var guardas := 0
	while _ar_ativa and _ar_passo <= 0.0 and guardas < 8:
		guardas += 1
		var sobra := -_ar_passo
		_ar_indice += 1
		_aplicar_quadro_respiracao(_ar_indice)
		_ar_passo -= sobra
