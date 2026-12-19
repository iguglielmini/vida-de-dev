class_name CompositorPet
extends Node2D
## Um compositor por instância de pet. Um AnimatedSprite2D, cache de SpriteFrames.
## Canvas 128×112, âncora (64, 104). Sem Timer por quadro e sem I/O no avanço.

const QUADRO_REDUZIDO := {
	"parado": 0,
	"andar": 1,
	"latir": 1,
	"miar": 1,
	"comer": 1,
	"comer_sem_pote": 1,
	"beber": 1,
	"beber_sem_pote": 1,
	"carinho": 1,
	"nadar": 3,
	"observar": 3,
	"dormir": 1,
}

var raca := ""
var tipo := ""
var usa_pote_na_cena := false
var _sprite: AnimatedSprite2D
var _parado: Sprite2D
var _acao := ""
var _acao_pedida := ""
var _olha_direita := true
var _reduzir := false
var _resta_ms := 0.0
var _um_tiro := false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_sprite = AnimatedSprite2D.new()
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_parado = Sprite2D.new()
	_parado.centered = false
	_parado.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_parado.visible = false
	add_child(_parado)
	_sprite.animation_finished.connect(_ao_terminar)


func _ready() -> void:
	_atualizar_reducao()
	if not is_inside_tree():
		return
	var configs := get_node_or_null("/root/Settings")
	if configs != null and configs.has_signal("mudou") and not configs.mudou.is_connected(_atualizar_reducao):
		configs.mudou.connect(_atualizar_reducao)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_sprite.pause()
	elif what == NOTIFICATION_UNPAUSED:
		if not _reduzir and _acao != "":
			_sprite.play()
	elif what == NOTIFICATION_EXIT_TREE:
		encerrar()


func _process(delta: float) -> void:
	if not _um_tiro or not _reduzir:
		return
	_resta_ms -= delta * 1000.0
	if _resta_ms <= 0.0:
		_ao_terminar()


func definir(nova_raca: String, novo_tipo: String) -> void:
	raca = nova_raca
	tipo = novo_tipo
	_acao = ""
	_acao_pedida = ""
	_um_tiro = false
	_resta_ms = 0.0
	var quadros := CatalogoPets.sprite_frames(raca)
	if quadros != null:
		_sprite.sprite_frames = quadros
		_sprite.visible = true
		_parado.visible = false
		tocar(CatalogoPets.descanso(tipo, _reduzir))
		return
	_sprite.sprite_frames = null
	_sprite.visible = false
	_parado.texture = CatalogoPets.sprite(raca)
	_parado.visible = _parado.texture != null
	_aplicar_espelho()


func tocar(acao: String) -> bool:
	if raca == "" or tipo == "":
		return false
	if not CatalogoPets.acao_permitida(tipo, acao):
		return false
	var nome := CatalogoPets.acao_na_cena(tipo, acao, usa_pote_na_cena)
	if nome == "":
		return false
	if _acao_pedida == acao and _acao == nome and (_sprite.is_playing() or _reduzir):
		_aplicar_espelho()
		return true
	_acao_pedida = acao
	_acao = nome
	_atualizar_reducao()
	if _sprite.sprite_frames == null:
		_aplicar_espelho()
		return true
	if not _sprite.sprite_frames.has_animation(nome):
		return false
	_um_tiro = not _sprite.sprite_frames.get_animation_loop(nome)
	_resta_ms = _duracao_ms(nome) if _um_tiro else 0.0
	_sprite.animation = nome
	if _reduzir:
		_sprite.pause()
		_sprite.frame = _quadro_reduzido(nome)
	else:
		_sprite.play(nome)
	_aplicar_espelho()
	return true


func definir_olhando_direita(direita: bool) -> void:
	_olha_direita = direita
	_aplicar_espelho()


func olhar_direita() -> bool:
	return _olha_direita


func acao_atual() -> String:
	return _acao_pedida


func animacao_atual() -> String:
	return _acao


func quadro_atual() -> int:
	if _sprite.visible:
		return _sprite.frame
	return 0


func esta_tocando() -> bool:
	return _sprite.visible and _sprite.is_playing()


func usa_fallback() -> bool:
	return _parado.visible


func tem_pote_incorporado() -> bool:
	return CatalogoPets.usa_pote_incorporado(tipo, _acao_pedida, usa_pote_na_cena)


func tamanho() -> Vector2:
	return CatalogoPets.TAMANHO_SPRITE


func encerrar() -> void:
	_um_tiro = false
	_resta_ms = 0.0
	_sprite.stop()
	set_process(false)


func _ao_terminar() -> void:
	if not _um_tiro:
		return
	_um_tiro = false
	_resta_ms = 0.0
	tocar(CatalogoPets.descanso(tipo, _reduzir))


func _atualizar_reducao() -> void:
	if is_inside_tree():
		var configs := get_node_or_null("/root/Settings")
		_reduzir = configs != null and bool(configs.get("reduzir_movimento"))
	if _acao == "":
		return
	if _sprite.sprite_frames == null:
		return
	if _reduzir:
		_sprite.pause()
		_sprite.frame = _quadro_reduzido(_acao)
	elif not _sprite.is_playing() and is_inside_tree() and not get_tree().paused:
		_sprite.play(_acao)


func _aplicar_espelho() -> void:
	var espelhar := false
	if tipo != "peixe":
		var desenho_direita := CatalogoPets.orientacao(raca) == "direita"
		espelhar = _olha_direita != desenho_direita
	_sprite.flip_h = espelhar
	_parado.flip_h = espelhar
	# flip_h espelha o desenho no mesmo retângulo. A âncora (64, 104) não muda.
	_sprite.position = Vector2.ZERO
	_parado.position = Vector2.ZERO


func _quadro_reduzido(nome: String) -> int:
	var pedido := int(QUADRO_REDUZIDO.get(nome, 0))
	if _sprite.sprite_frames == null or not _sprite.sprite_frames.has_animation(nome):
		return 0
	return mini(pedido, _sprite.sprite_frames.get_frame_count(nome) - 1)


func _duracao_ms(nome: String) -> float:
	if _sprite.sprite_frames == null or not _sprite.sprite_frames.has_animation(nome):
		return 0.0
	var total := 0.0
	var velocidade := _sprite.sprite_frames.get_animation_speed(nome)
	if velocidade <= 0.0:
		velocidade = 10.0
	for i in _sprite.sprite_frames.get_frame_count(nome):
		total += _sprite.sprite_frames.get_frame_duration(nome, i) * 1000.0 / velocidade
	return total
