extends Control
## Abertura: terminal "instalando a carreira", logo e ida automática para o menu.
## Qualquer toque ou tecla pula. Com "Reduzir movimento", mostra tudo de uma vez.
## A digitação toca clique de tecla no barramento Efeitos.

const PROXIMA_CENA := "res://scenes/menu/tela_inicial.tscn"
const LINHAS := [
	["$ git clone vida-de-dev", Paleta.VERDE, 0.8],
	["$ npm install", Paleta.VERDE, 0.6],
	["  instalando café........ ok", Paleta.CINZA_CLARO, 0.9],
	["  instalando síndrome do impostor... ok", Paleta.CINZA_CLARO, 1.1],
	["  instalando prazos irreais... ok", Paleta.CINZA_CLARO, 0.9],
]
const PAUSA_ENTRE_LINHAS := 0.2

@onready var _terminal: VBoxContainer = %Terminal
@onready var _linha_carreira: HBoxContainer = %LinhaCarreira
@onready var _barra: ProgressBar = %Barra
@onready var _cursor: Label = %Cursor
@onready var _marca: VBoxContainer = %Marca

var _saindo := false
var _som: SomDigitacao


func _ready() -> void:
	_linha_carreira.modulate.a = 0.0
	_marca.modulate.a = 0.0
	_som = SomDigitacao.new()
	add_child(_som)
	Som.tocar_titulo()
	var rotulos: Array[Label] = []
	for linha in LINHAS:
		var rotulo := Label.new()
		rotulo.theme_type_variation = "Terminal"
		rotulo.text = linha[0]
		rotulo.add_theme_color_override("font_color", linha[1])
		rotulo.visible_ratio = 0.0
		_terminal.add_child(rotulo)
		rotulos.append(rotulo)
	_terminal.move_child(_linha_carreira, -1)

	if Settings.reduzir_movimento:
		for r in rotulos:
			r.visible_ratio = 1.0
		_linha_carreira.modulate.a = 1.0
		_barra.value = 87
		_marca.modulate.a = 1.0
		await get_tree().create_timer(2.0).timeout
		_ir_para_menu()
		return

	_som.acompanhar(rotulos)

	_piscar_cursor()
	var t := create_tween()
	for i in rotulos.size():
		t.tween_property(rotulos[i], "visible_ratio", 1.0, LINHAS[i][2])
		t.tween_interval(PAUSA_ENTRE_LINHAS)
	t.tween_property(_linha_carreira, "modulate:a", 1.0, 0.1)
	t.tween_property(_barra, "value", 87.0, 1.4)
	t.tween_interval(0.3)
	t.tween_property(_marca, "modulate:a", 1.0, 1.2)
	t.tween_interval(1.5)
	t.tween_callback(_ir_para_menu)


func _unhandled_input(event: InputEvent) -> void:
	var tocou: bool = event is InputEventScreenTouch and event.pressed
	var clicou: bool = event is InputEventMouseButton and event.pressed
	var teclou: bool = event is InputEventKey and event.pressed
	if tocou or clicou or teclou:
		_ir_para_menu()


func _piscar_cursor() -> void:
	var t := create_tween().set_loops()
	t.tween_interval(0.5)
	t.tween_callback(func(): _cursor.visible = not _cursor.visible)


func _ir_para_menu() -> void:
	if _saindo:
		return
	_saindo = true
	if _som != null:
		_som.parar()
	Transicao.ir_para(PROXIMA_CENA)
