class_name LinhaCandidatura
extends Button
## Linha do histórico de candidaturas do Linkadão: empresa, cargo, etapa e o próximo passo.

const ALTURA := 44.0

var candidatura: Dictionary = {}
var _destaque: Panel
var _pulso: Tween


func configurar(c: Dictionary, largura: float) -> void:
	candidatura = c
	custom_minimum_size = Vector2(largura, ALTURA)
	focus_mode = Control.FOCUS_ALL
	tooltip_text = "%s · %s" % [c["cargo"], c["empresa"]]
	add_theme_stylebox_override("normal", EstiloLinkadao.caixa(Paleta.FUNDO_MENU, Paleta.LILAS, 1, 4))
	add_theme_stylebox_override("hover", EstiloLinkadao.caixa(Paleta.FUNDO_MENU.lightened(0.08), Paleta.AZUL_FOCO, 1, 4))
	add_theme_stylebox_override("pressed", EstiloLinkadao.caixa(Paleta.FUNDO_MENU.darkened(0.2), Paleta.AMARELO, 1, 4))
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margem.add_theme_constant_override("margin_left", 6)
	margem.add_theme_constant_override("margin_right", 6)
	margem.add_theme_constant_override("margin_top", 4)
	margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margem)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margem.add_child(linha)
	linha.add_child(EstiloLinkadao.logo(c["empresa_id"], c["empresa"], "3f6fc4"))
	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.add_theme_constant_override("separation", -2)
	textos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(textos)
	textos.add_child(EstiloLinkadao.rotulo(c["cargo"], 15, Paleta.PAPEL))
	var detalhe := "%s · enviada no dia %d" % [c["empresa"], c["dia_envio"]]
	if not str(c["salario_texto"]).is_empty():
		detalhe += " · " + c["salario_texto"]
	textos.add_child(EstiloLinkadao.rotulo(detalhe, 13, Paleta.CINZA_CLARO))
	var lado := VBoxContainer.new()
	lado.custom_minimum_size = Vector2(150, 0)
	lado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(lado)
	var etapa := EstiloLinkadao.rotulo(c["etapa_nome"], 14, _cor_da_etapa(c["etapa"]))
	etapa.name = "Etapa"
	etapa.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lado.add_child(etapa)
	var proximo := EstiloLinkadao.rotulo(str(c["estado"].get("texto", "")), 13, Paleta.AMARELO if c["estado"].get("destaque", false) else Paleta.CINZA_CLARO)
	proximo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lado.add_child(proximo)
	_destaque = Panel.new()
	_destaque.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var borda := StyleBoxFlat.new()
	borda.draw_center = false
	borda.border_color = Paleta.AMARELO
	borda.set_border_width_all(3)
	_destaque.add_theme_stylebox_override("panel", borda)
	_destaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_destaque.visible = false
	add_child(_destaque)
	focus_entered.connect(_destacar.bind(true))
	focus_exited.connect(_destacar.bind(false))
	EstiloLinkadao.retorno_de_toque(self)


func _destacar(ligado: bool) -> void:
	_destaque.visible = ligado
	if _pulso:
		_pulso.kill()
		_pulso = null
	_destaque.modulate.a = 1.0
	if ligado:
		_pulso = EstiloLinkadao.pulsar(_destaque, 0.45, 0.6)


func acao() -> String:
	return str(candidatura.get("estado", {}).get("acao", ""))


static func _cor_da_etapa(etapa: String) -> Color:
	match etapa:
		"proposta", "contratada", "aprovada":
			return Paleta.VERDE
		"teste", "entrevista":
			return Paleta.AMARELO
		"enviada":
			return Paleta.AZUL_FOCO
	return Paleta.ROSA
