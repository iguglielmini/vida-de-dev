extends Control
## Tela inicial: terraço em pixel art, logo e menu (Continuar, Novo jogo, Opções, Sair).
## "Continuar" só aparece quando existe save. "Sair" some no celular.

const CENA_CASA := "res://scenes/casa/casa.tscn"
const CENA_NOVO_JOGO := "res://scenes/novo_jogo/novo_jogo.tscn"
const CENA_OPCOES := preload("res://scenes/opcoes/opcoes.tscn")
const CAMINHO_MANIFESTO := "res://assets/art/menu/inicial_v2/manifesto.json"

@onready var _continuar: Button = %Continuar
@onready var _info_save: Label = %InfoSave
@onready var _novo: Button = %NovoJogo
@onready var _opcoes: Button = %Opcoes
@onready var _sair: Button = %Sair
@onready var _painel_menu: Control = %PainelMenu
@onready var _logo: TextureRect = %Logo
@onready var _versao: Label = %Versao
@onready var _arte: MenuInicialArte = %Arte
@onready var _palco: Control = %Palco

var _confirmando_novo := false
var _estilo_ativo: StyleBoxFlat
var _estilo_normal: StyleBoxFlat


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_versao.text = "v%s · protótipo" % ProjectSettings.get_setting("application/config/version", "0.1")
	_preparar_estilos()
	_aplicar_ui_do_manifesto()

	var tem_save := _atualizar_save()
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
	_sair.pressed.connect(_on_sair)
	Settings.mudou.connect(_ao_mudar_settings)
	get_viewport().size_changed.connect(_ajustar_area_segura)

	(_continuar if tem_save else _novo).grab_focus()
	_ao_mudar_settings()
	_ajustar_area_segura()
	Som.tocar_titulo()


func _preparar_estilos() -> void:
	_estilo_ativo = StyleBoxFlat.new()
	_estilo_ativo.bg_color = Paleta.AMARELO
	_estilo_ativo.content_margin_left = 13.0
	_estilo_ativo.content_margin_right = 6.0
	_estilo_normal = StyleBoxFlat.new()
	_estilo_normal.bg_color = Color(0, 0, 0, 0)
	_estilo_normal.content_margin_left = 13.0
	_estilo_normal.content_margin_right = 6.0


func _aplicar_ui_do_manifesto() -> void:
	var bruto: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO_MANIFESTO))
	if typeof(bruto) != TYPE_DICTIONARY:
		return
	var ui: Dictionary = (bruto as Dictionary).get("ui", {})
	var logo: Dictionary = ui.get("logo", {})
	_posicionar(_logo, logo.get("posicao", [222, 21]), logo.get("tamanho", [400, 50]))
	_posicionar(%Subtitulo, ui.get("subtitulo", [222, 72, 400, 22]))
	var painel: Dictionary = ui.get("painel", {})
	_posicionar(%PainelArte, painel.get("posicao", [422, 104]), painel.get("tamanho", [308, 205]))
	_posicionar(_painel_menu, painel.get("posicao", [422, 104]), painel.get("tamanho", [308, 205]))
	_posicionar(_info_save, ui.get("resumo_save", [454, 157, 260, 22]))
	var linhas: Array = ui.get("linhas", [120, 185, 224, 263])
	var botoes: Array[Button] = [_continuar, _novo, _opcoes, _sair]
	for i in botoes.size():
		var y := int(linhas[i]) if i < linhas.size() else 120 + i * 39
		botoes[i].position = Vector2(436, y)
		botoes[i].size = Vector2(280, 35)
	var rodape_y := int(ui.get("rodape_y", 354))
	_versao.position = Vector2(72, rodape_y)
	_versao.size = Vector2(286, 24)
	%Dica.position = Vector2(573, rodape_y)
	%Dica.size = Vector2(232, 24)


func _posicionar(no: Control, origem: Variant, tamanho: Variant = null) -> void:
	if tamanho == null and typeof(origem) == TYPE_ARRAY and (origem as Array).size() >= 4:
		var caixa: Array = origem
		no.position = Vector2(int(caixa[0]), int(caixa[1]))
		no.size = Vector2(int(caixa[2]), int(caixa[3]))
		return
	var pos: Array = origem
	var tam: Array = tamanho
	no.position = Vector2(int(pos[0]), int(pos[1]))
	no.size = Vector2(int(tam[0]), int(tam[1]))


## Mostra "Continuar" só quando existe save. Devolve se existe.
func _atualizar_save() -> bool:
	var tem_save := SaveSystem.tem_save()
	_continuar.visible = tem_save
	_info_save.visible = tem_save
	if tem_save:
		_info_save.text = _resumo_do_save()
	return tem_save


func _resumo_do_save() -> String:
	var s := GameState.from_dict(SaveSystem.ler())
	if Consequencias.encerrado(s):
		return "%s · %s · %s" % [s.nome, str(s.fim_de_jogo.get("titulo", "Fim de jogo")), GameClock.formatar_data_curta(s.dia)]
	return "%s · %s · %s" % [s.nome, GameClock.formatar_data_curta(s.dia), Finance.formatar_curto(s.saldo, s.moeda)]


func _atualizar_seta(botao: Button, focado: bool) -> void:
	botao.text = ("▶ " if focado else "   ") + str(botao.get_meta("rotulo"))
	var ativo := focado and botao.visible and not botao.disabled
	var estilo := _estilo_ativo if ativo else _estilo_normal
	for estado in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		botao.add_theme_stylebox_override(estado, estilo)
	var cor := Paleta.TINTA if ativo else Paleta.PAPEL
	for chave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		botao.add_theme_color_override(chave, cor)
	botao.add_theme_color_override("font_disabled_color", Paleta.TEXTO_DESATIVADO)
	botao.add_theme_font_size_override("font_size", 26)


func _on_continuar() -> void:
	if Game.continuar():
		Som.parar_musica()
		if Consequencias.encerrado(Game.state):
			Transicao.ir_para("res://scenes/fim_de_jogo/fim_de_jogo.tscn")
			return
		Transicao.ir_para(CENA_CASA if Trabalho.pode_dormir(Game.state) else "res://scenes/trabalho/trabalho.tscn")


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
	# O save antigo só é substituído quando o jogador confirma no fim do Novo jogo.
	Som.parar_musica()
	Transicao.ir_para(CENA_NOVO_JOGO)


func _abrir_opcoes() -> void:
	_painel_menu.hide()
	%PainelArte.hide()
	var opcoes = CENA_OPCOES.instantiate()
	add_child(opcoes)
	opcoes.fechada.connect(_fechar_opcoes)


func _fechar_opcoes() -> void:
	_painel_menu.show()
	%PainelArte.show()
	_atualizar_save() # o save pode ter sido apagado nas opções
	_opcoes.grab_focus()


func _on_sair() -> void:
	_painel_menu.hide()
	Game.sair_do_jogo()


func _ao_mudar_settings() -> void:
	if _arte != null:
		_arte.reduzir_forcado = false
		_arte.atualizar_movimento()


func _ajustar_area_segura() -> void:
	_palco.set_anchors_preset(Control.PRESET_CENTER)
	_palco.offset_left = -422.0
	_palco.offset_top = -195.0
	_palco.offset_right = 422.0
	_palco.offset_bottom = 195.0
	var janela := DisplayServer.window_get_size()
	if janela.x <= 0 or janela.y <= 0:
		return
	var segura := DisplayServer.get_display_safe_area()
	# Só aplica recorte se a área segura couber na janela. Valores de tela inteira
	# deslocariam o Palco para fora do canvas.
	if segura.size.x <= 0 or segura.size.y <= 0:
		return
	if segura.position.x < 0 or segura.position.y < 0:
		return
	if segura.position.x + segura.size.x > janela.x or segura.position.y + segura.size.y > janela.y:
		return
	if segura.position == Vector2i.ZERO and segura.size == janela:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var escala := Vector2(vp.x / float(janela.x), vp.y / float(janela.y))
	var area := Rect2(Vector2(segura.position) * escala, Vector2(segura.size) * escala)
	var centro := area.get_center()
	_palco.offset_left = centro.x - 422.0 - vp.x * 0.5
	_palco.offset_top = centro.y - 195.0 - vp.y * 0.5
	_palco.offset_right = centro.x + 422.0 - vp.x * 0.5
	_palco.offset_bottom = centro.y + 195.0 - vp.y * 0.5
