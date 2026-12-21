class_name CartaoOportunidade
extends Button
## Cartão de uma vaga no feed do Linkadão. Mostra só o essencial; o resto fica no detalhe.
## Focado ou com o mouse em cima, ganha borda dourada que pulsa (parada com reduzir movimento).

const ALTURA := 54.0
const LARGURA_LADO := 118.0

var oportunidade: Dictionary = {}
var _destaque: Panel
var _pulso: Tween
var _estado: Label


func configurar(op: Dictionary, estado: Dictionary, largura: float) -> void:
	oportunidade = op
	custom_minimum_size = Vector2(largura, ALTURA)
	focus_mode = Control.FOCUS_ALL
	text = ""
	tooltip_text = "%s · %s" % [op["cargo"], op["empresa"]]
	add_theme_stylebox_override("normal", EstiloLinkadao.caixa(Paleta.AZUL_NOITE, Paleta.AZUL, 2, 4))
	add_theme_stylebox_override("hover", EstiloLinkadao.caixa(Paleta.AZUL_NOITE.lightened(0.08), Paleta.AZUL_FOCO, 2, 4))
	add_theme_stylebox_override("pressed", EstiloLinkadao.caixa(Paleta.AZUL_NOITE.darkened(0.2), Paleta.AMARELO, 2, 4))
	add_theme_stylebox_override("hover_pressed", get_theme_stylebox("pressed"))
	var foco := StyleBoxEmpty.new()
	add_theme_stylebox_override("focus", foco)

	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 6 if lado in ["left", "right"] else 4)
	margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margem)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margem.add_child(linha)
	linha.add_child(EstiloLinkadao.logo(op["empresa_id"], op["empresa"], op["cor"]))

	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.add_theme_constant_override("separation", -2)
	textos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(textos)
	var cargo := EstiloLinkadao.rotulo(op["cargo"], 16, Paleta.PAPEL)
	cargo.name = "Cargo"
	textos.add_child(cargo)
	textos.add_child(EstiloLinkadao.rotulo("%s · %s · %s" % [op["empresa"], op["nivel_nome"], op["stack_nome"]], 14, Paleta.AZUL_FOCO))
	var local: String = op["local"] if not str(op["local"]).is_empty() else Linkadao.nome_modalidade(op["modalidade"])
	textos.add_child(EstiloLinkadao.rotulo("%s · %s · %s" % [op["contratacao"], local, op["regiao"]], 13, Paleta.CINZA_CLARO))

	var lado := VBoxContainer.new()
	lado.custom_minimum_size = Vector2(LARGURA_LADO, 0)
	lado.add_theme_constant_override("separation", 0)
	lado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(lado)
	var salario := EstiloLinkadao.rotulo(op["salario_texto"], 15, Paleta.AMARELO)
	salario.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lado.add_child(salario)
	_estado = EstiloLinkadao.rotulo("", 13, Paleta.CINZA_CLARO)
	_estado.name = "Estado"
	_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lado.add_child(_estado)
	atualizar_estado(estado)

	_destaque = Panel.new()
	_destaque.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_destaque.add_theme_stylebox_override("panel", _borda_destaque())
	_destaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_destaque.visible = false
	add_child(_destaque)
	focus_entered.connect(_destacar.bind(true))
	focus_exited.connect(_destacar.bind(false))
	EstiloLinkadao.retorno_de_toque(self)


## Estado da candidatura, quando há uma. Vaga nova sem candidatura mostra "Nova".
func atualizar_estado(estado: Dictionary) -> void:
	var etapa := str(estado.get("etapa", ""))
	if etapa.is_empty() and estado.get("acao", "") == "candidatar":
		_estado.text = "● Nova" if oportunidade.get("nova", false) else ""
		_estado.add_theme_color_override("font_color", Paleta.VERDE)
		return
	_estado.text = str(estado.get("texto", ""))
	_estado.add_theme_color_override("font_color", Paleta.AMARELO if estado.get("destaque", false) else Paleta.CINZA_CLARO)


func estado_texto() -> String:
	return _estado.text


func destacado() -> bool:
	return _destaque.visible


func confirmar_envio() -> void:
	EstiloLinkadao.estourar(_estado)


func _destacar(ligado: bool) -> void:
	_destaque.visible = ligado
	if _pulso:
		_pulso.kill()
		_pulso = null
	_destaque.modulate.a = 1.0
	if ligado:
		_pulso = EstiloLinkadao.pulsar(_destaque, 0.45, 0.6)


func _borda_destaque() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = Paleta.AMARELO
	sb.set_border_width_all(3)
	return sb
