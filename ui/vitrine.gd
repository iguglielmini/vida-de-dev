class_name Vitrine
extends PanelContainer
## Moldura com o palco, o personagem e o pet, usada no Novo jogo.
## Tamanho do protótipo: 260×282.

const PALCO := "res://assets/art/novo_jogo/palco.png"

var _retrato: RetratoDev
var _figura: FiguraPersonagem
var _pet: TextureRect
var _legenda: Label
var _aviso: Label


func _init() -> void:
	custom_minimum_size = Vector2(260, 282)
	clip_contents = true
	var moldura := StyleBoxFlat.new()
	moldura.bg_color = Color("1d1638")
	moldura.border_color = Paleta.PAPEL
	moldura.set_border_width_all(4)
	add_theme_stylebox_override("panel", moldura)

	var cena := Control.new()
	cena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cena)

	var palco := TextureRect.new()
	palco.texture = load(PALCO)
	palco.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	palco.stretch_mode = TextureRect.STRETCH_SCALE
	palco.position = Vector2(-3, -24)
	palco.size = Vector2(258, 300)
	cena.add_child(palco)

	_retrato = RetratoDev.new()
	cena.add_child(_retrato)
	_figura = FiguraPersonagem.new()
	_figura.visible = false
	cena.add_child(_figura)

	_pet = TextureRect.new()
	_pet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pet.stretch_mode = TextureRect.STRETCH_SCALE
	_pet.size = Vector2(132, 102)
	_pet.position = Vector2(124, 140)
	cena.add_child(_pet)

	_legenda = Label.new()
	_legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legenda.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_legenda.position = Vector2(0, 248)
	_legenda.size = Vector2(252, 24)
	_legenda.add_theme_color_override("font_color", Paleta.PAPEL)
	cena.add_child(_legenda)

	_aviso = Label.new()
	_aviso.position = Vector2(8, 8)
	_aviso.size = Vector2(244, 32)
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.add_theme_font_size_override("font_size", 14)
	_aviso.add_theme_color_override("font_color", Paleta.AMARELO)
	cena.add_child(_aviso)


## Mostra o personagem e, se houver, o pet ao lado.
func mostrar(aparencia: Dictionary, pet: Dictionary, legenda: String) -> void:
	var com_pet := not pet.is_empty()
	var figura: Control = _retrato
	if CatalogoPaper.combinacao_pronta(aparencia):
		_retrato.visible = false
		_figura.visible = true
		_figura.definir(aparencia)
		figura = _figura
	else:
		_figura.visible = false
		_retrato.visible = true
		_retrato.definir(aparencia, 1)
		_aviso.text = "Pintura antiga. A combinação ainda não está completa."
	_aviso.visible = not CatalogoPaper.combinacao_pronta(aparencia)
	_pet.visible = com_pet
	var sola := 244.0
	if figura == _figura:
		sola = float(ContratoPersonagem.pes().y)
	var base_y := sola - figura.size.y
	if com_pet:
		figura.position = Vector2(8, base_y)
		_pet.position = Vector2(112, 148)
		_pet.size = Vector2(124, 96)
	else:
		figura.position = Vector2((252.0 - figura.size.x) / 2.0, base_y)
		_pet.size = Vector2(132, 102)
	if _pet.visible:
		_pet.texture = textura_pet(pet["raca"])
	_legenda.text = legenda


static func textura_pet(raca: String) -> Texture2D:
	return load("res://assets/art/pets/%s.png" % raca)
