class_name Moradores
extends Control
## Coloca o personagem e o pet da partida dentro de um cômodo (escala ×2 das cenas).
## O motor decide; o compositor só apresenta. Gato anda mais devagar. Peixe fica no aquário.

@export var pe_personagem := Vector2(444, 250)
@export var canto_pet := Vector2(560, 252)
@export var area_passeio := Rect2(220, 254, 480, 36)

const PASSO := 0.15
const MotorScript := preload("res://core/pets_v2/comportamento_pet_v2.gd")
const RotaScript := preload("res://core/pets_v2/motor_rota_pet_v2.gd")

var _figura: FiguraPersonagem
var _pet: CompositorPet
var _motor: ComportamentoPetV2
var _rota: MotorRotaPetV2
var _tipo_pet := ""
var _raca_pet := ""
var _andando := false
var _tempo_passo := 0.0
var _no_ar := false
## Posição lógica em ponto flutuante. O sprite só recebe o pixel inteiro.
var _pe_pet_logico := Vector2.ZERO
var _deslocou_pet := false
var _sorteio := RandomNumberGenerator.new()
## Só o verificador liga isto para capturar comer/beber. O jogo real não autoriza estoque.
var recursos_captura := false
var motor_ativo := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_sorteio.randomize()
	_figura = FiguraPersonagem.new()
	add_child(_figura)
	if Game.state != null:
		mostrar(Game.state.personagem, Game.state.pet)
	if Game.has_signal("tempo_mudou") and not Game.tempo_mudou.is_connected(_ao_tempo):
		Game.tempo_mudou.connect(_ao_tempo)


func mostrar(aparencia: Dictionary, pet: Dictionary) -> void:
	_figura.definir(aparencia)
	if Game.state != null:
		_figura.definir_base(Expressoes.do_jogador(Game.state))
	_figura.position = pe_personagem - _figura.ancora_pes()
	_tipo_pet = "" if pet.is_empty() else str(pet["tipo"])
	_raca_pet = "" if pet.is_empty() else str(pet["raca"])
	_andando = false
	_no_ar = false
	_soltar_pet()
	if pet.is_empty():
		return
	_garantir_pet()
	_pet.visible = true
	_pet.usa_pote_na_cena = false
	_pet.definir(_raca_pet, _tipo_pet)
	_pet.definir_olhando_direita(true)
	_colocar_pet(canto_pet)
	_ligar_motor(pet)
	_aplicar_estado()


func reagir_cuidado() -> void:
	if _motor == null or _tipo_pet == "":
		return
	if _tipo_pet == "peixe":
		_motor.solicitar_observar()
	else:
		_motor.solicitar_carinho()
	_gravar_necessidades()
	_aplicar_estado()


func alimentar_captura() -> bool:
	if _motor == null:
		return false
	recursos_captura = true
	var ok := _motor.solicitar_comida(_contexto())
	_aplicar_estado()
	return ok


func dar_agua_captura() -> bool:
	if _motor == null:
		return false
	recursos_captura = true
	var ok := _motor.solicitar_agua(_contexto())
	_aplicar_estado()
	return ok


func definir_base(id: String) -> void:
	_figura.definir_base(id)


func tocar_expressao(id: String, duracao: float) -> void:
	_figura.tocar_expressao(id, duracao)


func definir_expressao(id: String) -> void:
	_figura.definir_expressao(id)


func resetar_expressao() -> void:
	_figura.resetar_expressao()


func _process(delta: float) -> void:
	if not motor_ativo or _motor == null or _pet == null or not _pet.visible:
		return
	var pausado := get_tree().paused
	_motor.pausar(pausado)
	if pausado:
		return
	if _reduzir_movimento() and _rota != null and _rota.em_rota() and _motor != null:
		var token_reduzir := _motor.token_rota()
		_rota.cancelar()
		if token_reduzir != 0:
			_motor.rota_falhou(token_reduzir)
		_andando = false
		_no_ar = false
	if _rota != null and _rota.em_rota() and _tipo_pet != "peixe" and not _reduzir_movimento():
		var pe := _pe_do_pet()
		var passo := _limitar_passeio(_rota.avancar(pe, delta, false))
		var desloc := passo - pe
		_deslocou_pet = desloc.length() > 0.01
		if absf(desloc.x) > 0.01:
			_pet.definir_olhando_direita(desloc.x > 0.0)
		if _pet.usa_fallback():
			_tempo_passo += delta
			if _tempo_passo >= PASSO:
				_tempo_passo = 0.0
				_no_ar = not _no_ar
		_colocar_pet(passo)
		_andando = _deslocou_pet or (_rota != null and _rota.em_rota())
	else:
		_deslocou_pet = false
		_andando = _motor.estado == "andar" and not _reduzir_movimento()
		if _motor.estado != "andar":
			_no_ar = false
	_motor.atualizar(delta, _contexto())
	_aplicar_estado()
	Game.pet_dormindo = _motor.estado == "dormir"


func _ligar_motor(pet: Dictionary) -> void:
	_motor = MotorScript.new()
	_rota = RotaScript.new()
	_motor.configurar(_raca_pet, pet, int(_sorteio.randi()), {"rota_timeout_s": 24.0})
	_motor.estado_mudou.connect(func(_estado: String) -> void: _aplicar_estado())
	_motor.destino_solicitado.connect(_ao_destino)
	_motor.consumo_solicitado.connect(_ao_consumo)
	_motor.necessidades_mudaram.connect(func(_valores: Dictionary) -> void: _gravar_necessidades())
	_rota.chegou.connect(_ao_chegar)
	_gravar_necessidades()


func _ao_tempo(_state: GameState) -> void:
	if _motor == null or Game.state == null:
		return
	_motor.aplicar_necessidades(Game.state.pet.get("necessidades", {}))


func _ao_destino(destino: String, token: int) -> void:
	if _pet == null or _tipo_pet == "peixe" or _reduzir_movimento():
		_motor.rota_falhou(token)
		return
	var pe := _pe_do_pet()
	var alvo := _ponto_passeio() if destino == "passeio" else pe
	if pe.distance_to(alvo) < 8.0:
		_motor.chegou_destino(token, _contexto())
		return
	_pet.definir_olhando_direita(alvo.x >= pe.x)
	var velocidade := 26.0 if _tipo_pet == "gato" else 40.0
	_rota.iniciar(token, PackedVector2Array([alvo]), velocidade)
	_andando = true
	_deslocou_pet = false
	_aplicar_estado()


func _ao_chegar(token: int) -> void:
	if _motor == null:
		return
	_andando = false
	_deslocou_pet = false
	_no_ar = false
	_motor.chegou_destino(token, _contexto())
	_aplicar_estado()


func _ao_consumo(recurso: String, token: int) -> void:
	if _motor == null:
		return
	var ctx := _contexto()
	var aceito := bool(ctx.get("comida_disponivel" if recurso == "comida" else "agua_disponivel", false))
	_motor.confirmar_consumo(token, aceito)
	_gravar_necessidades()
	_aplicar_estado()


func _contexto() -> Dictionary:
	return NecessidadesPet.contexto_casa(_reduzir_movimento(), recursos_captura)


func _ponto_passeio() -> Vector2:
	var r := area_passeio
	return Vector2(_sorteio.randf_range(r.position.x, r.end.x), _sorteio.randf_range(r.position.y, r.end.y)).round()


func _aplicar_estado() -> void:
	if _pet == null or _motor == null:
		return
	var acao := _motor.estado
	if acao == "":
		return
	if acao == "andar" and _reduzir_movimento():
		acao = CatalogoPets.descanso(_tipo_pet, true)
	elif acao == "andar" and not _andando and (_rota == null or not _rota.em_rota()):
		acao = CatalogoPets.descanso(_tipo_pet, false)
	_pet.tocar(acao)


func _reduzir_movimento() -> bool:
	if not is_inside_tree():
		return false
	var configs := get_node_or_null("/root/Settings")
	return configs != null and bool(configs.get("reduzir_movimento"))


func _limitar_passeio(pe: Vector2) -> Vector2:
	var r := area_passeio
	var y0 := minf(r.position.y, canto_pet.y)
	var y1 := maxf(r.end.y, canto_pet.y)
	return Vector2(clampf(pe.x, r.position.x, r.end.x), clampf(pe.y, y0, y1))


func _gravar_necessidades() -> void:
	if _motor == null or Game.state == null:
		return
	NecessidadesPet.gravar(Game.state, _motor.necessidades)


func _garantir_pet() -> void:
	if _pet != null and is_instance_valid(_pet):
		return
	_pet = CompositorPet.new()
	add_child(_pet)


func _soltar_pet() -> void:
	if _rota != null:
		_rota.cancelar()
	if _motor != null:
		_motor.definir_ativo(false)
		_gravar_necessidades()
	_motor = null
	_rota = null
	Game.pet_dormindo = false
	if _pet == null:
		return
	_pet.encerrar()
	_pet.queue_free()
	_pet = null
	_pe_pet_logico = Vector2.ZERO
	_deslocou_pet = false
	_andando = false


func _ancora_pet() -> Vector2:
	if CatalogoPets.sprite_v2(_raca_pet) or CatalogoPets.animacao_pronta(_raca_pet):
		return CatalogoPets.ANCORA
	return Vector2(0, CatalogoPets.PE_FALLBACK_CASA)


func _pe_do_pet() -> Vector2:
	if _pet == null:
		return canto_pet
	return _pe_pet_logico


func _colocar_pet(pe: Vector2) -> void:
	if _pet == null:
		return
	_pe_pet_logico = pe
	# Só o desenho arredonda. O passo seguinte parte da posição lógica.
	_pet.position = (pe - _ancora_pet() - Vector2(0, 2 if _no_ar else 0)).round()


func _notification(what: int) -> void:
	if _motor == null:
		return
	if what == NOTIFICATION_PAUSED:
		_motor.pausar(true)
	elif what == NOTIFICATION_UNPAUSED:
		_motor.pausar(false)


func _exit_tree() -> void:
	_soltar_pet()
	if Game.tempo_mudou.is_connected(_ao_tempo):
		Game.tempo_mudou.disconnect(_ao_tempo)
