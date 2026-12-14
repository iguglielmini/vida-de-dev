class_name Moradores
extends Control
## Coloca o personagem e o pet da partida dentro de um cômodo (escala ×2 das cenas).
## Posição dos pés na quitinete: personagem em x 444, pet a partir de x 498, chão em y 250.

@export var pe_personagem := Vector2(444, 250)
@export var canto_pet := Vector2(498, 252)

var _boneco: BonecoDev
var _pet: TextureRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boneco = BonecoDev.new()
	_boneco.escala = 2
	add_child(_boneco)
	_pet = TextureRect.new()
	_pet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pet.stretch_mode = TextureRect.STRETCH_SCALE
	_pet.size = Vector2(88, 68)
	add_child(_pet)
	if Game.state != null:
		mostrar(Game.state.personagem, Game.state.pet)


func mostrar(aparencia: Dictionary, pet: Dictionary) -> void:
	_boneco.aparencia = aparencia
	# O desenho tem os pés na linha 60 de 64 e o centro na coluna 18.
	_boneco.position = pe_personagem - Vector2(18, 60) * 2
	_pet.visible = not pet.is_empty()
	if _pet.visible:
		_pet.texture = Vitrine.textura_pet(pet["raca"])
		# Os sprites de pet têm as patas na linha 30.
		_pet.position = canto_pet - Vector2(0, 30 * 2)
