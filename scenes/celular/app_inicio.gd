extends AppCelular
## Tela inicial do celular: grade de apps, dormir e fechar.

## [id, nome, descrição, cor do ícone, app pronto?]
const APPS := [
	["vagas", "Linkadão", "Vagas", "3f6fc4", true],
	["trabalho", "Expediente", "Trabalhar", "2b9a68", true],
	["transporte", "Garagem", "Veículos", "e0a040", true],
	["mochila", "Mochila", "Itens", "8e5bd6", false],
	["imoveis", "Imóveis", "Moradia", "c0603a", false],
	["casa", "Casa", "Decorar", "e0475a", false],
	["mensagens", "Mensagens", "Recados", "25a060", true],
	["startup", "AbreFácil", "Startup", "3d3d4d", false],
]

var _primeiro: Button


func titulo() -> String:
	return "INÍCIO"


func subtitulo() -> String:
	var s := Game.state
	return "Saldo %s · %d contas abertas" % [Finance.formatar_curto(s.saldo, s.moeda), Banco.contas_abertas(s).size()]


func montar() -> void:
	var grade := GridContainer.new()
	grade.columns = 4
	grade.size = Vector2(LARGURA, 112)
	grade.add_theme_constant_override("h_separation", 6)
	grade.add_theme_constant_override("v_separation", 6)
	add_child(grade)
	for app in APPS:
		var b := _bloco(app)
		grade.add_child(b)
		if _primeiro == null:
			_primeiro = b

	var linha := HBoxContainer.new()
	linha.position = Vector2(0, 126)
	linha.size = Vector2(LARGURA, 36)
	linha.add_theme_constant_override("separation", 6)
	add_child(linha)
	var dormir := Button.new()
	dormir.text = "Dormir ▶ próximo dia"
	dormir.theme_type_variation = "Primario"
	dormir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dormir.pressed.connect(celular.dormir)
	linha.add_child(dormir)
	var fechar := Button.new()
	fechar.text = "Guardar o celular"
	fechar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fechar.pressed.connect(celular.fechar)
	linha.add_child(fechar)

	var dica := Label.new()
	dica.theme_type_variation = "Sub"
	dica.position = Vector2(0, 172)
	dica.size = Vector2(LARGURA, 24)
	dica.text = "O relógio continua andando com o celular aberto."
	add_child(dica)


func primeiro_foco() -> Control:
	return _primeiro


func _bloco(app: Array) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(132, 52)
	b.tooltip_text = app[1]
	var pronto: bool = app[4]
	b.disabled = not pronto
	if pronto:
		b.pressed.connect(celular.abrir_app.bind(app[0]))

	var linha := HBoxContainer.new()
	linha.position = Vector2(8, 6)
	linha.add_theme_constant_override("separation", 6)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(linha)
	var icone := Label.new()
	icone.text = str(app[1]).left(1)
	icone.theme_type_variation = "Titulo"
	icone.add_theme_color_override("font_color", Paleta.PAPEL)
	icone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icone.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icone.custom_minimum_size = Vector2(30, 30)
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(app[3]) if pronto else Paleta.TEXTO_DESATIVADO
	fundo.border_color = Paleta.TINTA
	fundo.set_border_width_all(2)
	icone.add_theme_stylebox_override("normal", fundo)
	linha.add_child(icone)
	var textos := VBoxContainer.new()
	textos.add_theme_constant_override("separation", 0)
	linha.add_child(textos)
	var nome := Label.new()
	nome.text = app[1]
	nome.add_theme_color_override("font_color", Paleta.TINTA)
	nome.add_theme_font_size_override("font_size", 18)
	textos.add_child(nome)
	var sub := Label.new()
	sub.text = app[2] if pronto else "em breve"
	sub.add_theme_color_override("font_color", Color("3d3d4d"))
	var novas := 0
	if app[0] == "mensagens":
		novas = ProcessoSeletivo.nao_lidas(Game.state)
	elif app[0] == "vagas":
		novas = GeradorVagas.novas_hoje(Game.state)
	if novas > 0:
		sub.text = "%d nova%s" % [novas, "" if novas == 1 else "s"]
		sub.add_theme_color_override("font_color", Paleta.VERMELHO)
	sub.add_theme_font_size_override("font_size", 14)
	textos.add_child(sub)
	for no in [icone, textos, nome, sub]:
		no.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b
