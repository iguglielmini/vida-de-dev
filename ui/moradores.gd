class_name Moradores
extends Control
## Coloca o personagem e o pet da partida dentro de um cômodo (escala ×2 das cenas).
## O pet passeia pelo chão sozinho: anda, para, cheira, troca de lado. Gato anda mais
## devagar e para mais; peixe fica no aquário. Com "Reduzir movimento", o pet fica parado.

## Pés do personagem e ponto de apoio do pet, em coordenadas do cômodo.
@export var pe_personagem := Vector2(444, 250)
@export var canto_pet := Vector2(560, 252)
## Área do chão onde o pet pode andar (x mínimo, y mínimo, x máximo, y máximo do pé).
@export var area_passeio := Rect2(220, 254, 480, 36)

const PASSO := 0.15 # segundos entre um "passo" e outro (o pet sobe e desce 2 px)

var _figura: FiguraPersonagem
var _pet: TextureRect
var _tipo_pet := ""
var _raca_pet := ""
var _alvo := Vector2.ZERO
var _andando := false
var _espera := 0.0
var _tempo_passo := 0.0
var _no_ar := false
var _sorteio := RandomNumberGenerator.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Mesmo dentro de uma cena que não pausa, o pet para quando o jogo pausa.
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_sorteio.randomize()
	_figura = FiguraPersonagem.new()
	add_child(_figura)
	_pet = TextureRect.new()
	_pet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pet.stretch_mode = TextureRect.STRETCH_KEEP
	_pet.size = CatalogoPets.TAMANHO_SPRITE
	add_child(_pet)
	if Game.state != null:
		mostrar(Game.state.personagem, Game.state.pet)


func mostrar(aparencia: Dictionary, pet: Dictionary) -> void:
	_figura.definir(aparencia)
	if Game.state != null:
		_figura.definir_base(Expressoes.do_jogador(Game.state))
	_figura.position = pe_personagem - _figura.ancora_pes()
	_pet.visible = not pet.is_empty()
	_tipo_pet = "" if pet.is_empty() else str(pet["tipo"])
	_raca_pet = "" if pet.is_empty() else str(pet["raca"])
	if _pet.visible:
		_pet.texture = CatalogoPets.sprite(_raca_pet)
		_aplicar_tamanho_pet()
		_colocar_pet(canto_pet)
		_andando = false
		_espera = _sorteio.randf_range(1.0, 2.5)


func definir_base(id: String) -> void:
	_figura.definir_base(id)


func tocar_expressao(id: String, duracao: float) -> void:
	_figura.tocar_expressao(id, duracao)


func definir_expressao(id: String) -> void:
	_figura.definir_expressao(id)


func resetar_expressao() -> void:
	_figura.resetar_expressao()


func _process(delta: float) -> void:
	if not _pet.visible or _tipo_pet == "peixe" or Settings.reduzir_movimento:
		return
	if not _andando:
		_espera -= delta
		if _espera <= 0.0:
			_sortear_destino()
		return
	var velocidade := 26.0 if _tipo_pet == "gato" else 40.0
	var pe := _pe_do_pet()
	var passo := pe.move_toward(_alvo, velocidade * delta)
	_tempo_passo += delta
	if _tempo_passo >= PASSO:
		_tempo_passo = 0.0
		_no_ar = not _no_ar
	_colocar_pet(passo)
	if passo.distance_to(_alvo) < 1.0:
		_andando = false
		_no_ar = false
		_colocar_pet(_alvo)
		# Gato fica mais tempo parado; cachorro volta a andar logo.
		_espera = _sorteio.randf_range(2.5, 6.0) if _tipo_pet == "gato" else _sorteio.randf_range(1.0, 3.5)


func _sortear_destino() -> void:
	var r := area_passeio
	_alvo = Vector2(_sorteio.randf_range(r.position.x, r.end.x), _sorteio.randf_range(r.position.y, r.end.y)).round()
	var pe := _pe_do_pet()
	if pe.distance_to(_alvo) < 30.0:
		_espera = 1.0
		return
	# Os sprites olham para a direita; vira para o lado em que vai andar.
	_pet.flip_h = _alvo.x < pe.x
	_andando = true


func _aplicar_tamanho_pet() -> void:
	_pet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if CatalogoPets.sprite_v2(_raca_pet):
		_pet.stretch_mode = TextureRect.STRETCH_KEEP
		_pet.size = CatalogoPets.TAMANHO_SPRITE
		return
	_pet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pet.size = CatalogoPets.TAMANHO_FALLBACK_CASA


func _ancora_pet() -> Vector2:
	if CatalogoPets.sprite_v2(_raca_pet):
		return CatalogoPets.ANCORA
	return Vector2(0, CatalogoPets.PE_FALLBACK_CASA)


func _pe_do_pet() -> Vector2:
	return _pet.position + _ancora_pet() + Vector2(0, 2 if _no_ar else 0)


## Coloca o ponto de apoio do pet no chão. V2 usa a âncora (64, 104).
func _colocar_pet(pe: Vector2) -> void:
	_pet.position = (pe - _ancora_pet() - Vector2(0, 2 if _no_ar else 0)).round()
