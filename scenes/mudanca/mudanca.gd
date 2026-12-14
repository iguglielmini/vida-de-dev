extends Control
## Cena da mudança: legendas em sequência na quitinete nova, o celular vibra com vagas
## e o jogador segue para a casa. "Pular" vai direto. Com "Reduzir movimento", mostra só o fim.

const CENA_CASA := "res://scenes/casa/casa.tscn"
const FADE := 0.45
const TEMPO_LEGENDA := 2.1

@onready var _legenda: Label = %Legenda
@onready var _aviso: PanelContainer = %Aviso
@onready var _pular: Button = %Pular
@onready var _continuar: Button = %Continuar

var _saindo := false


func _ready() -> void:
	if Game.state == null:
		Game.novo_jogo() # rodar a cena direto no editor (F6)
	var s := Game.state
	$Palco/Moradores.mostrar(s.personagem, s.pet)
	_pular.pressed.connect(_ir_para_casa)
	_continuar.pressed.connect(_ir_para_casa)
	_estilizar_aviso()
	_aviso.hide()
	_continuar.hide()

	var falas := [
		"Segunda-feira. Quitinete nova, caixas pelo chão.",
		_fala_do_pet(s.pet),
		"%s na conta e %s de aluguel em 30 dias. Bora arrumar emprego." % [
			Finance.formatar_curto(s.saldo, s.moeda), Finance.formatar_curto(s.aluguel, s.moeda)],
	]

	if Settings.reduzir_movimento:
		_legenda.text = falas[2]
		_mostrar_fim()
		return

	_legenda.modulate.a = 0.0
	var t := create_tween()
	for i in 2:
		t.tween_callback(func(): _legenda.text = falas[i])
		t.tween_property(_legenda, "modulate:a", 1.0, FADE)
		t.tween_interval(TEMPO_LEGENDA)
		t.tween_property(_legenda, "modulate:a", 0.0, FADE)
	t.tween_callback(func(): _legenda.text = falas[2])
	t.tween_property(_legenda, "modulate:a", 1.0, 0.8)
	t.tween_interval(0.6)
	t.tween_callback(_mostrar_fim)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_ir_para_casa()
		get_viewport().set_input_as_handled()


func _fala_do_pet(pet: Dictionary) -> String:
	if pet.is_empty():
		return "Silêncio total. Nem um pet pra dar bom dia."
	var nome := str(pet.get("nome", "")).strip_edges()
	if nome == "":
		nome = Catalogo.raca(pet["tipo"], pet["raca"]).get("nome", "pet")
	if pet["tipo"] == "peixe":
		return "O aquário do %s já está no lugar." % nome
	return "%s já escolheu o canto dele." % nome


func _mostrar_fim() -> void:
	_legenda.modulate.a = 1.0
	_aviso.show()
	_pular.hide()
	_continuar.show()
	_continuar.grab_focus()
	if Settings.reduzir_movimento:
		return
	# O celular vibrando: o aviso treme de um lado para o outro.
	var x := _aviso.position.x
	var t := create_tween().set_loops()
	t.tween_callback(func(): _aviso.position.x = x - 2)
	t.tween_interval(0.25)
	t.tween_callback(func(): _aviso.position.x = x + 2)
	t.tween_interval(0.25)


func _estilizar_aviso() -> void:
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Paleta.PAPEL
	fundo.border_color = Paleta.TINTA
	fundo.set_border_width_all(3)
	fundo.content_margin_left = 10
	fundo.content_margin_right = 10
	fundo.content_margin_top = 2
	fundo.content_margin_bottom = 4
	_aviso.add_theme_stylebox_override("panel", fundo)


func _ir_para_casa() -> void:
	if _saindo:
		return
	_saindo = true
	Transicao.ir_para(CENA_CASA)
