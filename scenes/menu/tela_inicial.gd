extends Control
## Tela inicial: cidade em parallax, logo e menu (Continuar, Novo jogo, Opções, Sair).
## "Continuar" só aparece quando existe save. "Sair" some no celular.

const CENA_CASA := "res://scenes/casa/casa.tscn"

@onready var _continuar: Button = %Continuar
@onready var _info_save: Label = %InfoSave
@onready var _novo: Button = %NovoJogo
@onready var _opcoes: Button = %Opcoes
@onready var _sair: Button = %Sair
@onready var _painel_menu: PanelContainer = %PainelMenu
@onready var _painel_opcoes: PanelContainer = %PainelOpcoes
@onready var _reduzir: CheckButton = %ReduzirMovimento
@onready var _voltar: Button = %Voltar
@onready var _logo: TextureRect = %Logo
@onready var _brilho: TextureRect = %Brilho
@onready var _estrelas: Control = %Estrelas
@onready var _versao: Label = %Versao

var _confirmando_novo := false
var _animacoes: Array[Tween] = []
var _logo_y := 0.0


func _ready() -> void:
	_versao.text = "v%s · protótipo" % ProjectSettings.get_setting("application/config/version", "0.1")
	_logo_y = _logo.position.y

	var tem_save := SaveSystem.tem_save()
	_continuar.visible = tem_save
	_info_save.visible = tem_save
	if tem_save:
		_info_save.text = _resumo_do_save()
	_sair.visible = not OS.has_feature("mobile")

	for botao: Button in [_continuar, _novo, _opcoes, _sair]:
		botao.set_meta("rotulo", botao.text)
		botao.mouse_entered.connect(botao.grab_focus)
		botao.focus_entered.connect(_atualizar_seta.bind(botao, true))
		botao.focus_exited.connect(_atualizar_seta.bind(botao, false))
		_atualizar_seta(botao, false)

	_continuar.pressed.connect(_on_continuar)
	_novo.pressed.connect(_on_novo_jogo)
	_opcoes.pressed.connect(_abrir_opcoes)
	_sair.pressed.connect(get_tree().quit)
	_voltar.pressed.connect(_fechar_opcoes)
	_reduzir.button_pressed = Settings.reduzir_movimento
	_reduzir.toggled.connect(Settings.set_reduzir_movimento)
	Settings.mudou.connect(_animar)

	_painel_opcoes.hide()
	(_continuar if tem_save else _novo).grab_focus()
	_animar()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _painel_opcoes.visible:
		_fechar_opcoes()
		get_viewport().set_input_as_handled()


func _resumo_do_save() -> String:
	var s := GameState.from_dict(SaveSystem.ler())
	return "Dia %d · %s · %s" % [s.dia, GameClock.nome_dia(s.dia), Finance.formatar_reais(s.saldo)]


func _atualizar_seta(botao: Button, focado: bool) -> void:
	botao.text = ("▶ " if focado else "   ") + str(botao.get_meta("rotulo"))


func _on_continuar() -> void:
	if Game.continuar():
		Transicao.ir_para(CENA_CASA)


func _on_novo_jogo() -> void:
	# Protege o save: com jogo salvo, pede um segundo toque para confirmar.
	if SaveSystem.tem_save() and not _confirmando_novo:
		_confirmando_novo = true
		_novo.set_meta("rotulo", "Apagar save?")
		_atualizar_seta(_novo, true)
		await get_tree().create_timer(3.0).timeout
		if is_instance_valid(_novo):
			_confirmando_novo = false
			_novo.set_meta("rotulo", "Novo jogo")
			_atualizar_seta(_novo, _novo.has_focus())
		return
	# TODO: quando a criação de personagem existir, ir para ela em vez da casa.
	Game.novo_jogo()
	Transicao.ir_para(CENA_CASA)


func _abrir_opcoes() -> void:
	_painel_menu.hide()
	_painel_opcoes.show()
	_reduzir.grab_focus()


func _fechar_opcoes() -> void:
	_painel_opcoes.hide()
	_painel_menu.show()
	_opcoes.grab_focus()


## Animações de enfeite. Todas param com "Reduzir movimento".
func _animar() -> void:
	for t in _animacoes:
		t.kill()
	_animacoes.clear()
	_logo.position.y = _logo_y
	_brilho.modulate.a = 1.0
	for estrela: Control in _estrelas.get_children():
		estrela.modulate.a = 1.0
	if Settings.reduzir_movimento:
		return

	var logo := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	logo.tween_property(_logo, "position:y", _logo_y - 6, 1.5)
	logo.tween_property(_logo, "position:y", _logo_y, 1.5)
	_animacoes.append(logo)

	var brilho := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	brilho.tween_property(_brilho, "modulate:a", 0.5, 1.2)
	brilho.tween_property(_brilho, "modulate:a", 1.0, 1.2)
	_animacoes.append(brilho)

	var atraso := 0.0
	for estrela: Control in _estrelas.get_children():
		var t := create_tween().set_loops()
		t.tween_interval(0.8 + atraso)
		t.tween_property(estrela, "modulate:a", 0.2, 0.0)
		t.tween_interval(0.8)
		t.tween_property(estrela, "modulate:a", 1.0, 0.0)
		_animacoes.append(t)
		atraso += 0.3
