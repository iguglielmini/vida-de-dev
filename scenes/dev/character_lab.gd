extends Control
## Laboratório interno. Valida PNGs do paper doll antes de entrarem no jogo.

const _CABELOS := [["careca", "Careca"], ["curto", "Curto"], ["longo", "Longo"], ["cacheado", "Cacheado"]]
const _PECAS := [["camiseta", "Camiseta"], ["moletom", "Moletom"], ["camisa", "Social"]]
const _BARBAS := [["nenhuma", "Sem"], ["curta", "Curta"], ["longa", "Longa"], ["bigode", "Bigode"]]
const _EXPRESSOES := [
	["neutro", "Neutro"], ["feliz", "Feliz"], ["cansado", "Cansado"],
	["irritado", "Irritado"], ["confuso", "Confuso"], ["entediado", "Entediado"],
	["sarcastico", "Irônico"], ["desesperado", "Desespero"], ["concentrado", "Foco"],
]

var _aparencia := {
	"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto",
	"peca": "camiseta", "oculos": false, "barba": false,
	"pele": "f2b48a", "cor_cabelo": "3b2418", "cor_roupa": "e0475a", "cor_calca": "34508a",
	"barba_estilo": "nenhuma", "expressao": "neutro", "cores_personalizadas": [],
}
var _comparado := {}
var _ligados := {}
var _escala := 1
var _ancoras := true
var _guia := true
var _fase := 0.0
var _folha: Control
var _slot_a: Quadro
var _slot_b: Quadro
var _status: Label
var _resolucao: Label
var _faltas: Label
var _barba: CheckButton
var _rosto := ControladorExpressao.new()
var _posto_modo := false
var _posto_digitando := false
var _posto_reduzir := false
var _posto_pausado := false
var _posto_preset := "m"
var _posto_ligados := {
	"pele": true, "cabelo": true, "roupa": true, "calca": true, "calcado": true,
}
var _posto: PostoTrabalho
var _posto_nota: Label
var _quadro_posto_mostrado := ""
var _rolagem: ScrollContainer
var _direita: ScrollContainer
var _caminhada_modo := false
var _caminhada_pausado := false
var _caminhada_reduzir := false
var _caminhada_andando := false
var _caminhada_direcao := "frente"
var _caminhada_quadro := 0
var _caminhada_fase := 0.0
var _caminhada_pe := Vector2(430, 342)
var _caminhada_token := 1
var _rota_caminhada := MotorRotaPetV2.new()
var _palco_caminhada: Control
var _quarto_caminhada: CompositorMoradia
var _figura_caminhada: FiguraPersonagem
var _marca_caminhada: Control
var _caminhada_nota: Label
var _hud_caminhada: HBoxContainer
const _FAIXA_CAMINHADA := Rect2(220, 318, 500, 36)


func _ready() -> void:
	for nome in ContratoPersonagem.ordem():
		_ligados[str(nome)] = true
	var palco := $Palco
	_montar_palco_caminhada(palco)
	_rolagem = ScrollContainer.new()
	_rolagem.position = Vector2(8, 8)
	_rolagem.size = Vector2(468, 374)
	_rolagem.z_index = 2
	palco.add_child(_rolagem)
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size = Vector2(448, 0)
	coluna.add_theme_constant_override("separation", 4)
	_rolagem.add_child(coluna)
	_montar_controles(coluna)
	_direita = ScrollContainer.new()
	_direita.position = Vector2(484, 8)
	_direita.size = Vector2(348, 374)
	palco.add_child(_direita)
	_folha = Control.new()
	_direita.add_child(_folha)
	_slot_a = Quadro.new()
	_folha.add_child(_slot_a)
	_slot_b = Quadro.new()
	_folha.add_child(_slot_b)
	_posto = PostoTrabalho.new()
	_posto.visible = false
	_posto.position = Vector2(0, 24)
	_folha.add_child(_posto)
	_atualizar()


func _process(delta: float) -> void:
	if _slot_a == null:
		return
	if _caminhada_modo:
		_passo_caminhada(delta)
		return
	if _posto_modo:
		_slot_a.position.y = 0.0
		if _posto != null and _status != null and _posto.quadro_atual() != _quadro_posto_mostrado:
			_quadro_posto_mostrado = _posto.quadro_atual()
			_status.text = "Posto · demonstração %s · %s · digitando %s · reduzir %s · pausa %s" % [
				PostoV1.rotulo_preset(_posto_preset),
				_quadro_posto_mostrado,
				"sim" if _posto_digitando else "não",
				"sim" if _posto.reduzir_forcado else "não",
				"sim" if _posto_pausado else "não",
			]
		return
	var configs := get_node_or_null("/root/Settings")
	var parado := configs != null and bool(configs.get("reduzir_movimento"))
	if parado:
		_slot_a.position.y = 0.0
	else:
		_fase += delta
		var passo := 0.0
		if int(_fase * 2.0) % 2 == 0:
			passo = 1.0
		_slot_a.position.y = -passo
		if _rosto.avancar_rosto(delta) or _rosto.avancar_respiracao(delta):
			_refrescar_rosto()


func _montar_controles(coluna: VBoxContainer) -> void:
	var titulo := Label.new()
	titulo.text = "Character Lab"
	titulo.theme_type_variation = "Titulo"
	coluna.add_child(titulo)
	_montar_posto(coluna)
	_montar_caminhada(coluna)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(440, 0)
	coluna.add_child(_status)
	var animacao := HBoxContainer.new()
	animacao.add_theme_constant_override("separation", 6)
	coluna.add_child(animacao)
	_botao(animacao, "Piscar", _piscar_agora)
	_botao(animacao, "Falar", _falar_agora)
	_botao(animacao, "Parar", _parar_agora)
	var ar := HBoxContainer.new()
	ar.add_theme_constant_override("separation", 6)
	coluna.add_child(ar)
	_botao(ar, "Respirar", _respirar_agora, 86)
	_botao(ar, "Parar ar", _parar_ar, 86)
	_botao(ar, "Base", _ver_base, 72)
	_botao(ar, "Inspirar", _ver_inspirar, 86)
	_botao(ar, "Ar+rosto", _ar_com_rosto, 86)
	_resolucao = Label.new()
	coluna.add_child(_resolucao)
	_escolha(coluna, "Sexo", [["m", "M"], ["f", "F"]], "sexo")
	_escolha(coluna, "Corpo", [["magro", "Magro"], ["medio", "Médio"], ["musculoso", "Músculo"], ["gordo", "Gordo"]], "corpo")
	_escolha(coluna, "Altura", [["baixo", "Baixo"], ["medio", "Médio"], ["alto", "Alto"]], "altura")
	_escolha(coluna, "Cabelo", _CABELOS, "cabelo")
	_escolha(coluna, "Barba", _BARBAS, "barba_estilo")
	_escolha(coluna, "Rosto", _EXPRESSOES, "expressao")
	_escolha(coluna, "Roupa", _PECAS, "peca")
	var detalhes := HBoxContainer.new()
	detalhes.add_theme_constant_override("separation", 8)
	coluna.add_child(detalhes)
	_marca(detalhes, "Óculos", "oculos")
	_barba = _marca(detalhes, "Barba", "barba")
	_marca(detalhes, "Âncoras", "ancoras")
	_marca(detalhes, "Guia", "guia")
	var cores := HBoxContainer.new()
	cores.add_theme_constant_override("separation", 6)
	coluna.add_child(cores)
	_ciclo(cores, "Pele", "pele", Catalogo.PELES)
	_ciclo(cores, "Cabelo", "cor_cabelo", Catalogo.CORES_CABELO)
	_ciclo(cores, "Roupa", "cor_roupa", Catalogo.CORES_ROUPA)
	var nota := Label.new()
	nota.text = "Pele e cabelo recoloram quando o mapa existe. Olho, boca e contorno ficam pintados."
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.custom_minimum_size = Vector2(440, 0)
	nota.add_theme_color_override("font_color", Paleta.AMARELO)
	coluna.add_child(nota)
	var acoes := HBoxContainer.new()
	acoes.add_theme_constant_override("separation", 6)
	coluna.add_child(acoes)
	_botao(acoes, "Escala ×1/×2", _trocar_escala)
	_botao(acoes, "Fixar comparação", _fixar)
	_botao(acoes, "Exportar", _exportar)
	var camadas := HFlowContainer.new()
	camadas.add_theme_constant_override("h_separation", 6)
	coluna.add_child(camadas)
	for nome in ContratoPersonagem.ordem():
		var marca := CheckButton.new()
		marca.text = str(nome)
		marca.button_pressed = true
		marca.add_theme_font_size_override("font_size", 16)
		marca.toggled.connect(_camada.bind(str(nome)))
		camadas.add_child(marca)
	_faltas = Label.new()
	_faltas.autowrap_mode = TextServer.AUTOWRAP_OFF
	coluna.add_child(_faltas)


func _montar_posto(coluna: VBoxContainer) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	coluna.add_child(linha)
	var modo := CheckButton.new()
	modo.text = "Posto"
	modo.add_theme_font_size_override("font_size", 16)
	modo.toggled.connect(_alternar_posto)
	linha.add_child(modo)
	_botao(linha, "V1 M", _preset_posto.bind("m"), 64)
	_botao(linha, "V1 F", _preset_posto.bind("f"), 64)
	_botao(linha, "Parado", _posto_parado, 72)
	_botao(linha, "Digitando", _posto_digitando_agora, 90)
	var fisicos := HFlowContainer.new()
	fisicos.add_theme_constant_override("h_separation", 6)
	fisicos.add_theme_constant_override("v_separation", 4)
	coluna.add_child(fisicos)
	for preset in ["m_magro", "m_medio", "m_musculoso", "m_gordo", "f_magro", "f_medio", "f_musculoso", "f_gordo"]:
		_botao(fisicos, "V2A %s" % PostoV1.rotulo_preset(preset), _preset_posto.bind(preset), 92)
	var cores := HBoxContainer.new()
	cores.add_theme_constant_override("separation", 6)
	coluna.add_child(cores)
	_ciclo(cores, "Pele posto", "pele", Catalogo.PELES)
	_ciclo(cores, "Cabelo posto", "cor_cabelo", Catalogo.CORES_CABELO)
	_ciclo(cores, "Roupa posto", "cor_roupa", Catalogo.CORES_ROUPA)
	_ciclo(cores, "Calça posto", "cor_calca", Catalogo.CORES_CALCA)
	_botao(cores, "Pintada", _pintada_posto, 80)
	var extras := HBoxContainer.new()
	extras.add_theme_constant_override("separation", 6)
	coluna.add_child(extras)
	var reduzir := CheckButton.new()
	reduzir.text = "Reduzir posto"
	reduzir.add_theme_font_size_override("font_size", 16)
	reduzir.toggled.connect(_reduzir_posto)
	extras.add_child(reduzir)
	var pausa := CheckButton.new()
	pausa.text = "Pausar posto"
	pausa.add_theme_font_size_override("font_size", 16)
	pausa.toggled.connect(_pausar_posto)
	extras.add_child(pausa)
	var ancoras := CheckButton.new()
	ancoras.text = "Encaixes"
	ancoras.button_pressed = true
	ancoras.add_theme_font_size_override("font_size", 16)
	ancoras.toggled.connect(_encaixes_posto)
	extras.add_child(ancoras)
	var camadas := HFlowContainer.new()
	camadas.add_theme_constant_override("h_separation", 6)
	coluna.add_child(camadas)
	for nome in PostoV1.ORDEM_CAMADAS:
		var marca := CheckButton.new()
		marca.text = "posto %s" % nome
		marca.button_pressed = true
		marca.add_theme_font_size_override("font_size", 16)
		marca.toggled.connect(_camada_posto.bind(str(nome)))
		camadas.add_child(marca)
	_posto_nota = Label.new()
	_posto_nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_posto_nota.custom_minimum_size = Vector2(440, 0)
	_posto_nota.add_theme_color_override("font_color", Paleta.AMARELO)
	_posto_nota.text = "Posto desligado. O laboratório frontal continua igual. No posto, a seleção atual de sexo, físico, altura, roupa, cabelo e acessório é a aparência da pose de costas."
	coluna.add_child(_posto_nota)


func _montar_caminhada(coluna: VBoxContainer) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	coluna.add_child(linha)
	var modo := CheckButton.new()
	modo.text = "Caminhada"
	modo.add_theme_font_size_override("font_size", 16)
	modo.toggled.connect(_alternar_caminhada)
	linha.add_child(modo)
	_botao(linha, "V3A M", _preset_caminhada.bind("m"), 72)
	_botao(linha, "V3A F", _preset_caminhada.bind("f"), 72)
	_botao(linha, "Reiniciar", _reiniciar_caminhada, 90)
	var dirs := HBoxContainer.new()
	dirs.add_theme_constant_override("separation", 6)
	coluna.add_child(dirs)
	_botao(dirs, "Frente", _andar_caminhada.bind("frente"), 72)
	_botao(dirs, "Costas", _andar_caminhada.bind("costas"), 72)
	_botao(dirs, "Direita", _andar_caminhada.bind("direita"), 80)
	_botao(dirs, "Esquerda", _andar_caminhada.bind("esquerda"), 86)
	var extras := HBoxContainer.new()
	extras.add_theme_constant_override("separation", 6)
	coluna.add_child(extras)
	var reduzir := CheckButton.new()
	reduzir.text = "Reduzir caminhada"
	reduzir.add_theme_font_size_override("font_size", 16)
	reduzir.toggled.connect(_reduzir_caminhada)
	extras.add_child(reduzir)
	var pausa := CheckButton.new()
	pausa.text = "Pausar caminhada"
	pausa.add_theme_font_size_override("font_size", 16)
	pausa.toggled.connect(_pausar_caminhada)
	extras.add_child(pausa)
	_caminhada_nota = Label.new()
	_caminhada_nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caminhada_nota.custom_minimum_size = Vector2(440, 0)
	_caminhada_nota.add_theme_color_override("font_color", Paleta.AMARELO)
	_caminhada_nota.text = "Caminhada desligada. O piloto V3A cobre só médio, médio, camiseta, cabelo curto e Pintada. Sem pose válida, o laboratório não troca a aparência."
	coluna.add_child(_caminhada_nota)


func _montar_palco_caminhada(palco: Control) -> void:
	_palco_caminhada = Control.new()
	_palco_caminhada.visible = false
	_palco_caminhada.set_anchors_preset(Control.PRESET_FULL_RECT)
	_palco_caminhada.z_index = 1
	_palco_caminhada.mouse_filter = Control.MOUSE_FILTER_STOP
	_palco_caminhada.gui_input.connect(_clique_caminhada)
	palco.add_child(_palco_caminhada)
	_quarto_caminhada = CompositorMoradia.new()
	_quarto_caminhada.configurar(
		"quitinete",
		CatalogoMoradiasV1.layout_inicial(),
		"brasil",
		"Paraíba",
		12 * 60,
	)
	_palco_caminhada.add_child(_quarto_caminhada)
	_figura_caminhada = FiguraPersonagem.new()
	_palco_caminhada.add_child(_figura_caminhada)
	_marca_caminhada = MarcaCaminhada.new()
	_marca_caminhada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco_caminhada.add_child(_marca_caminhada)
	_hud_caminhada = HBoxContainer.new()
	_hud_caminhada.position = Vector2(8, 6)
	_hud_caminhada.add_theme_constant_override("separation", 6)
	_palco_caminhada.add_child(_hud_caminhada)
	_botao(_hud_caminhada, "Sair", _sair_caminhada, 64)
	_botao(_hud_caminhada, "V3A M", _preset_caminhada.bind("m"), 72)
	_botao(_hud_caminhada, "V3A F", _preset_caminhada.bind("f"), 72)
	_botao(_hud_caminhada, "Frente", _andar_caminhada.bind("frente"), 72)
	_botao(_hud_caminhada, "Costas", _andar_caminhada.bind("costas"), 72)
	_botao(_hud_caminhada, "Direita", _andar_caminhada.bind("direita"), 80)
	_botao(_hud_caminhada, "Esquerda", _andar_caminhada.bind("esquerda"), 86)
	_botao(_hud_caminhada, "Pausa", _alternar_pausa_caminhada, 70)
	_botao(_hud_caminhada, "Reduzir", _alternar_reduzir_caminhada, 80)
	_botao(_hud_caminhada, "Reiniciar", _reiniciar_caminhada, 90)
	_botao(_hud_caminhada, "Âncoras", _alternar_ancoras_caminhada, 80)


func _escolha(pai: Control, rotulo: String, opcoes: Array, chave: String) -> void:
	var linha: Control = HFlowContainer.new() if opcoes.size() > 5 else HBoxContainer.new()
	linha.add_theme_constant_override("separation", 4)
	linha.add_theme_constant_override("h_separation", 4)
	linha.add_theme_constant_override("v_separation", 4)
	if linha is HFlowContainer:
		linha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.custom_minimum_size.x = 430
	pai.add_child(linha)
	var nome := Label.new()
	nome.text = rotulo
	nome.custom_minimum_size = Vector2(64, 0)
	nome.add_theme_font_size_override("font_size", 16)
	linha.add_child(nome)
	var grupo := ButtonGroup.new()
	for opcao in opcoes:
		var botao := Button.new()
		botao.text = str(opcao[1])
		botao.toggle_mode = true
		botao.button_group = grupo
		botao.button_pressed = str(opcao[0]) == str(_aparencia.get(chave, ""))
		botao.set_meta("chave_aparencia", chave)
		botao.set_meta("valor_aparencia", str(opcao[0]))
		botao.custom_minimum_size = Vector2(72, 28)
		botao.add_theme_font_size_override("font_size", 16)
		botao.pressed.connect(_definir.bind(chave, opcao[0]))
		linha.add_child(botao)


func _marca(pai: Control, rotulo: String, chave: String) -> CheckButton:
	var marca := CheckButton.new()
	marca.text = rotulo
	marca.add_theme_font_size_override("font_size", 16)
	if chave == "ancoras":
		marca.button_pressed = _ancoras
		marca.toggled.connect(_ver_ancoras)
	elif chave == "guia":
		marca.button_pressed = _guia
		marca.toggled.connect(_ver_guia)
	else:
		marca.button_pressed = bool(_aparencia[chave])
		marca.toggled.connect(_ligar.bind(chave))
	pai.add_child(marca)
	return marca


func _ciclo(pai: Control, rotulo: String, chave: String, lista: Array) -> void:
	var botao := Button.new()
	botao.text = rotulo
	botao.custom_minimum_size = Vector2(88, 28)
	botao.add_theme_font_size_override("font_size", 16)
	botao.pressed.connect(_proxima_cor.bind(chave, lista))
	pai.add_child(botao)


func _botao(pai: Control, rotulo: String, chamada: Callable, largura := 120) -> void:
	var botao := Button.new()
	botao.text = rotulo
	botao.custom_minimum_size = Vector2(largura, 28)
	botao.add_theme_font_size_override("font_size", 16)
	botao.pressed.connect(chamada)
	pai.add_child(botao)


func definir_vista(aparencia: Dictionary, ancoras_ligadas: bool, guia_ligada: bool, escala: int) -> void:
	for chave in aparencia:
		_aparencia[chave] = aparencia[chave]
	var estilo := str(_aparencia.get("barba_estilo", ""))
	if estilo == "nenhuma":
		_aparencia["barba"] = false
	elif estilo != "":
		_aparencia["barba"] = true
	_ancoras = ancoras_ligadas
	_guia = guia_ligada
	_escala = maxi(1, mini(escala, 4))
	_atualizar()
	_sincronizar_botoes()


func _sincronizar_botoes() -> void:
	for botao in find_children("*", "BaseButton", true, false):
		if botao is CheckButton:
			if botao.text == "Âncoras":
				botao.set_pressed_no_signal(_ancoras)
			elif botao.text == "Guia":
				botao.set_pressed_no_signal(_guia)
			elif botao.text == "Óculos":
				botao.set_pressed_no_signal(bool(_aparencia.get("oculos", false)))
			elif botao.text == "Barba":
				botao.set_pressed_no_signal(bool(_aparencia.get("barba", false)))
			elif botao.text == "Posto V1":
				botao.set_pressed_no_signal(_posto_modo)
			elif botao.text == "Caminhada":
				botao.set_pressed_no_signal(_caminhada_modo)
			elif botao.text == "Posto":
				botao.set_pressed_no_signal(_posto_modo)
		elif botao is Button and botao.toggle_mode and str(botao.get_meta("chave_aparencia", "")) != "":
			var chave := str(botao.get_meta("chave_aparencia"))
			var valor := str(botao.get_meta("valor_aparencia"))
			botao.set_pressed_no_signal(valor == str(_aparencia.get(chave, "")))


func _definir(chave: String, valor) -> void:
	_aparencia[chave] = valor
	if chave == "sexo" and str(valor) == "f":
		_aparencia["barba"] = false
		_aparencia["barba_estilo"] = "nenhuma"
	if chave == "barba_estilo":
		_aparencia["barba"] = str(valor) != "nenhuma"
	_atualizar()


func _ligar(ligado: bool, chave: String) -> void:
	_aparencia[chave] = ligado
	if chave == "barba":
		_aparencia["barba_estilo"] = "curta" if ligado else "nenhuma"
	_atualizar()


func _ver_ancoras(ligado: bool) -> void:
	_ancoras = ligado
	_atualizar()


func _ver_guia(ligado: bool) -> void:
	_guia = ligado
	_atualizar()


func _camada(ligado: bool, nome: String) -> void:
	_ligados[nome] = ligado
	_atualizar()


func _proxima_cor(chave: String, lista: Array) -> void:
	var atual := str(_aparencia[chave])
	var indice := 0
	for i in lista.size():
		if str(lista[i][0]) == atual:
			indice = (i + 1) % lista.size()
	_aparencia[chave] = lista[indice][0]
	var cores: Array = _aparencia.get("cores_personalizadas", [])
	cores = cores.duplicate()
	if chave not in cores:
		cores.append(chave)
	_aparencia["cores_personalizadas"] = cores
	_atualizar()


func _trocar_escala() -> void:
	_escala = 1 if _escala == 2 else 2
	_atualizar()


func _fixar() -> void:
	_comparado = _aparencia.duplicate(true)
	_atualizar()


func _exportar() -> void:
	var resultado: Dictionary = PaperDoll.montar(_aparencia, _ligados)
	var img: Image = resultado["imagem"]
	var caminho := "user://character_lab.png"
	img.save_png(caminho)
	_status.text = "Exportado em %s. Camadas usadas: %d." % [
		ProjectSettings.globalize_path(caminho), resultado["usados"].size(),
	]


func _visual() -> Dictionary:
	var dados := _aparencia.duplicate()
	dados["quadro_rosto"] = _rosto.quadro_rosto()
	dados["respiracao"] = "base" if _parado() else _rosto.quadro_respiracao()
	return dados


func _parado() -> bool:
	var configs := get_node_or_null("/root/Settings")
	return configs != null and bool(configs.get("reduzir_movimento"))


func _respirar_agora() -> void:
	_rosto.iniciar_respiracao()
	_refrescar_rosto()


func _parar_ar() -> void:
	_rosto.parar_respiracao()
	_refrescar_rosto()


func _ver_base() -> void:
	_rosto.exibir_respiracao("base")
	_refrescar_rosto()


func _ver_inspirar() -> void:
	_rosto.exibir_respiracao("inspirar")
	_refrescar_rosto()


func _ar_com_rosto() -> void:
	_rosto.iniciar_respiracao()
	_rosto.comecar_fala()
	_rosto.disparar_piscar()
	_refrescar_rosto()


func _piscar_agora() -> void:
	_rosto.disparar_piscar()
	_refrescar_rosto()


func _falar_agora() -> void:
	_rosto.comecar_fala()
	_refrescar_rosto()


func _parar_agora() -> void:
	_rosto.parar_animacao()
	_refrescar_rosto()


func _refrescar_rosto() -> void:
	if _slot_a == null:
		return
	_slot_a.mostrar(_visual(), _ligados, _escala, _guia, _ancoras)
	if _status == null:
		return
	var texto := _status.text
	var inicio := texto.find("Rosto ")
	var fim := texto.find(". Cabelo")
	if inicio < 0 or fim <= inicio:
		return
	_status.text = texto.substr(0, inicio) + "Rosto %s · %s. Ar %s" % [
		str(_aparencia.get("expressao", "neutro")), _rosto.quadro_rosto(), _rosto.quadro_respiracao(),
	] + texto.substr(fim)


func ativar_posto(ligado: bool) -> void:
	_posto_modo = ligado
	if ligado:
		_caminhada_modo = false
		_parar_rota_caminhada()
	_sincronizar_botoes()
	_atualizar()


func ativar_caminhada(ligado: bool) -> void:
	_caminhada_modo = ligado
	if ligado:
		_posto_modo = false
	else:
		_parar_rota_caminhada()
	_sincronizar_botoes()
	_atualizar()


func escolher_preset_caminhada(sexo: String) -> void:
	_preset_caminhada(sexo)


func andar_caminhada(direcao: String) -> void:
	_andar_caminhada(direcao)


func definir_reduzir_caminhada(ligado: bool) -> void:
	_reduzir_caminhada(ligado)


func definir_pausa_caminhada(ligado: bool) -> void:
	_pausar_caminhada(ligado)


func reiniciar_animacao_caminhada() -> void:
	_reiniciar_caminhada()


func pe_caminhada() -> Vector2:
	return _caminhada_pe


func caminhada_andando() -> bool:
	return _caminhada_andando


func quadro_caminhada() -> int:
	return _caminhada_quadro


func direcao_caminhada() -> String:
	return _caminhada_direcao


func _alternar_caminhada(ligado: bool) -> void:
	ativar_caminhada(ligado)


func _sair_caminhada() -> void:
	ativar_caminhada(false)


func _alternar_pausa_caminhada() -> void:
	_caminhada_pausado = not _caminhada_pausado
	_atualizar_figura_caminhada()


func _alternar_reduzir_caminhada() -> void:
	_caminhada_reduzir = not _caminhada_reduzir
	_atualizar_figura_caminhada()


func _alternar_ancoras_caminhada() -> void:
	_ancoras = not _ancoras
	_quarto_caminhada.definir_ancoras(_ancoras)
	_atualizar_figura_caminhada()


func _preset_caminhada(sexo: String) -> void:
	_caminhada_modo = true
	_posto_modo = false
	_aplicar_preset_caminhada(sexo)
	_atualizar()


func _aplicar_preset_caminhada(sexo: String) -> void:
	var piloto := CatalogoCaminhadaV3A.aparencia_piloto(sexo)
	for chave in piloto:
		_aparencia[chave] = piloto[chave]
	_sincronizar_botoes()


func _andar_caminhada(direcao: String) -> void:
	if not _caminhada_modo:
		ativar_caminhada(true)
	if CatalogoCaminhadaV3A.preset_de(_aparencia) == "":
		_atualizar()
		return
	_caminhada_direcao = direcao
	var alvo := _alvo_caminhada(direcao)
	_caminhada_fase = 0.0
	_caminhada_quadro = 0
	_caminhada_token += 1
	_rota_caminhada.iniciar(_caminhada_token, PackedVector2Array([alvo]), CatalogoCaminhadaV3A.velocidade(direcao))
	_caminhada_andando = not _caminhada_pe.is_equal_approx(alvo)
	_atualizar_figura_caminhada()


func _alvo_caminhada(direcao: String) -> Vector2:
	var faixa := _FAIXA_CAMINHADA
	var alvo := _caminhada_pe
	match direcao:
		"direita":
			alvo.x = faixa.end.x if _caminhada_pe.x < faixa.end.x - 8.0 else faixa.position.x
		"esquerda":
			alvo.x = faixa.position.x if _caminhada_pe.x > faixa.position.x + 8.0 else faixa.end.x
		"frente":
			alvo.y = faixa.end.y if _caminhada_pe.y < faixa.end.y - 4.0 else faixa.position.y
		"costas":
			alvo.y = faixa.position.y if _caminhada_pe.y > faixa.position.y + 4.0 else faixa.end.y
	alvo.x = clampf(alvo.x, faixa.position.x, faixa.end.x)
	alvo.y = clampf(alvo.y, faixa.position.y, faixa.end.y)
	return alvo


func _reiniciar_caminhada() -> void:
	_caminhada_fase = 0.0
	_caminhada_quadro = 0
	_atualizar_figura_caminhada()


func _reduzir_caminhada(ligado: bool) -> void:
	_caminhada_reduzir = ligado
	_atualizar_figura_caminhada()


func _pausar_caminhada(ligado: bool) -> void:
	_caminhada_pausado = ligado


func _parar_rota_caminhada() -> void:
	_rota_caminhada.cancelar()
	_caminhada_andando = false
	_caminhada_fase = 0.0
	_caminhada_quadro = 0


func _passo_caminhada(delta: float) -> void:
	if _figura_caminhada == null:
		return
	var configs := get_node_or_null("/root/Settings")
	var reduzir := _caminhada_reduzir or (configs != null and bool(configs.get("reduzir_movimento")))
	if _caminhada_pausado:
		_atualizar_figura_caminhada()
		return
	if _rota_caminhada.em_rota():
		var anterior := _caminhada_pe
		_caminhada_pe = _rota_caminhada.avancar(_caminhada_pe, delta, false)
		var distancia := _caminhada_pe.distance_to(anterior)
		if distancia > 0.0:
			var vel := CatalogoCaminhadaV3A.velocidade(_caminhada_direcao)
			_caminhada_fase = CatalogoCaminhadaV3A.avancar_fase(_caminhada_fase, distancia, vel)
			_caminhada_quadro = CatalogoCaminhadaV3A.quadro_de_fase(_caminhada_fase, reduzir)
			_caminhada_andando = true
		if not _rota_caminhada.em_rota():
			_caminhada_andando = false
			_caminhada_fase = 0.0
			_caminhada_quadro = 0
	else:
		_caminhada_andando = false
	_atualizar_figura_caminhada()


func _atualizar_caminhada() -> void:
	if _rolagem != null:
		_rolagem.visible = false
	if _direita != null:
		_direita.visible = false
	if _posto != null:
		_posto.visible = false
	_slot_a.visible = false
	_slot_b.visible = false
	_palco_caminhada.visible = true
	_quarto_caminhada.definir_ancoras(_ancoras)
	_atualizar_figura_caminhada()
	var preset := CatalogoCaminhadaV3A.preset_de(_aparencia)
	_caminhada_nota.text = "Caminhada V3A candidata. Preset %s. Direção %s. Quadro %s. %s. A casa jogável continua sem caminhada." % [
		preset if preset != "" else "sem pose",
		_caminhada_direcao,
		str(_caminhada_quadro) if _caminhada_andando else "repouso",
		"andando" if _caminhada_andando else "parado",
	]
	_status.text = "Caminhada · %s · pé %s · reduzir %s · pausa %s" % [
		preset if preset != "" else "fallback frontal",
		str(Vector2i(roundi(_caminhada_pe.x), roundi(_caminhada_pe.y))),
		"sim" if _caminhada_reduzir else "não",
		"sim" if _caminhada_pausado else "não",
	]
	_resolucao.text = "Personagem %d×%d · âncora (%d, %d) · escala ×1" % [
		ContratoPersonagem.largura(), ContratoPersonagem.altura(),
		ContratoPersonagem.pes().x, ContratoPersonagem.pes().y,
	]
	_faltas.text = ""
	if preset != "":
		for item in CatalogoCaminhadaV3A.ausentes(preset):
			_faltas.text += "ausente  %s\n" % item


func _atualizar_figura_caminhada() -> void:
	if _figura_caminhada == null:
		return
	var configs := get_node_or_null("/root/Settings")
	var reduzir := _caminhada_reduzir or (configs != null and bool(configs.get("reduzir_movimento")))
	var quadro := 0 if reduzir else _caminhada_quadro
	_figura_caminhada.definir_caminhada(_aparencia, _caminhada_direcao, quadro, _caminhada_andando)
	var pe_visual := Vector2(roundi(_caminhada_pe.x), roundi(_caminhada_pe.y))
	var ancora := _figura_caminhada.ancora_pes()
	_figura_caminhada.position = pe_visual - ancora
	_marca_caminhada.visible = _ancoras
	_marca_caminhada.position = pe_visual
	if _caminhada_modo and _status != null:
		_status.text = "Caminhada · %s · pé %s · reduzir %s · pausa %s" % [
			CatalogoCaminhadaV3A.preset_de(_aparencia) if CatalogoCaminhadaV3A.preset_de(_aparencia) != "" else "fallback frontal",
			str(Vector2i(pe_visual)),
			"sim" if reduzir else "não",
			"sim" if _caminhada_pausado else "não",
		]


func _clique_caminhada(evento: InputEvent) -> void:
	if not _caminhada_modo:
		return
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		if CatalogoCaminhadaV3A.preset_de(_aparencia) == "":
			return
		var destino := _palco_caminhada.get_local_mouse_position()
		destino.x = clampf(destino.x, _FAIXA_CAMINHADA.position.x, _FAIXA_CAMINHADA.end.x)
		destino.y = clampf(destino.y, _FAIXA_CAMINHADA.position.y, _FAIXA_CAMINHADA.end.y)
		var vetor := destino - _caminhada_pe
		if vetor.length() < 1.0:
			return
		_caminhada_direcao = CatalogoCaminhadaV3A.direcao_do_vetor(vetor)
		_caminhada_fase = 0.0
		_caminhada_quadro = 0
		_caminhada_token += 1
		_rota_caminhada.iniciar(
			_caminhada_token,
			PackedVector2Array([destino]),
			CatalogoCaminhadaV3A.velocidade(_caminhada_direcao),
		)
		_caminhada_andando = true


func escolher_preset_posto(preset: String) -> void:
	_preset_posto(preset)


func definir_digitando_posto(ligado: bool) -> void:
	_posto_digitando = ligado
	_atualizar()


func recolorir_posto(chave: String, lista: Array) -> void:
	_proxima_cor(chave, lista)


func restaurar_pintada_posto() -> void:
	_pintada_posto()


func definir_reduzir_posto(ligado: bool) -> void:
	_posto_reduzir = ligado
	_atualizar()


func definir_pausa_posto(ligado: bool) -> void:
	_pausar_posto(ligado)


func _alternar_posto(ligado: bool) -> void:
	ativar_posto(ligado)


func _preset_posto(preset: String) -> void:
	_posto_preset = preset
	_posto_modo = true
	_aplicar_preset_demo(preset)
	_atualizar()


func _aplicar_preset_demo(preset: String) -> void:
	var demo := PostoV1.aparencia_demo(preset, _aparencia)
	for chave in ["sexo", "corpo", "altura", "peca", "cabelo", "oculos", "barba", "barba_estilo"]:
		_aparencia[chave] = demo[chave]
	_sincronizar_botoes()


func _posto_parado() -> void:
	_posto_digitando = false
	_atualizar()


func _posto_digitando_agora() -> void:
	_posto_digitando = true
	_atualizar()


func _pintada_posto() -> void:
	var cores: Array = _aparencia.get("cores_personalizadas", [])
	var limpas: Array = []
	for chave in cores:
		if str(chave) not in ["pele", "cor_cabelo", "cor_roupa", "cor_calca"]:
			limpas.append(chave)
	_aparencia["cores_personalizadas"] = limpas
	_atualizar()


func _reduzir_posto(ligado: bool) -> void:
	_posto_reduzir = ligado
	_atualizar()


func _pausar_posto(ligado: bool) -> void:
	_posto_pausado = ligado
	if _posto != null:
		_posto.notification(Node.NOTIFICATION_PAUSED if ligado else Node.NOTIFICATION_UNPAUSED)
	_atualizar()


func _encaixes_posto(ligado: bool) -> void:
	_ancoras = ligado
	if _posto != null:
		_posto.definir_ancoras(ligado)


func _camada_posto(ligado: bool, nome: String) -> void:
	_posto_ligados[nome] = ligado
	_atualizar()


func _aparencia_posto() -> Dictionary:
	return _aparencia.duplicate(true)


func _atualizar() -> void:
	if _caminhada_modo:
		_atualizar_caminhada()
		return
	if _palco_caminhada != null:
		_palco_caminhada.visible = false
	if _rolagem != null:
		_rolagem.visible = true
		_rolagem.size = Vector2(468, 374)
	if _direita != null:
		_direita.visible = true
	if _posto_modo:
		_atualizar_posto()
		return
	if _posto != null:
		_posto.visible = false
	_slot_a.visible = true
	_slot_b.visible = true
	var resultado: Dictionary = _slot_a.mostrar(_visual(), _ligados, _escala, _guia, _ancoras)
	_slot_a.titulo.text = "Ao vivo"
	if _comparado.is_empty():
		_slot_b.doll.visible = false
		_slot_b.guia.visible = _guia
		_slot_b.marcas.visivel = false
		_slot_b.titulo.text = "Comparação"
		_slot_b._ajustar_guia(_escala)
	else:
		_slot_b.doll.visible = true
		_slot_b.mostrar(_comparado, _ligados, _escala, _guia, _ancoras)
		_slot_b.titulo.text = "Fixado"
	var largura := ContratoPersonagem.largura() * _escala
	var altura := ContratoPersonagem.altura() * _escala + 28
	_slot_b.position = Vector2(largura + 16, 0)
	_folha.custom_minimum_size = Vector2(largura * 2 + 32, altura)
	_barba.disabled = str(_aparencia["sexo"]) == "f"
	_barba.set_pressed_no_signal(bool(_aparencia["barba"]))
	var faltam := CatalogoPaper.ausentes()
	var total := ContratoPersonagem.obrigatorios().size()
	var usados: Array = resultado["usados"]
	var sexo := str(_aparencia.get("sexo", "m"))
	for botao in find_children("*", "Button", true, false):
		if str(botao.get_meta("chave_aparencia", "")) != "expressao":
			continue
		var id := str(botao.get_meta("valor_aparencia", ""))
		var ok := CatalogoPaper.expressao_disponivel(sexo, id)
		botao.disabled = not ok
		var rotulo := id
		for opcao in _EXPRESSOES:
			if str(opcao[0]) == id:
				rotulo = str(opcao[1])
		botao.text = rotulo if ok else "%s · falta" % rotulo
	_status.text = "Prova %d/%d. Camadas %d. Rosto %s · %s. Ar %s. Cabelo %s #%s. Pele #%s." % [
		total - faltam.size(), total, usados.size(),
		str(_aparencia.get("expressao", "neutro")), _rosto.quadro_rosto(), _rosto.quadro_respiracao(),
		str(_aparencia.get("cabelo", "")), str(_aparencia.get("cor_cabelo", "")),
		str(_aparencia.get("pele", "")),
	]
	_resolucao.text = "Nativo %d×%d · escala ×%d · desenho %d×%d" % [
		ContratoPersonagem.largura(), ContratoPersonagem.altura(), _escala,
		ContratoPersonagem.largura() * _escala, ContratoPersonagem.altura() * _escala,
	]
	var texto := ""
	for item in faltam:
		texto += "ausente  %s\n" % item
	for item in ContratoPersonagem.preparados():
		var relativo := str(item)
		var estado := "presente" if CatalogoPaper.existe(relativo) else "sem arquivo"
		texto += "preparado %s  %s\n" % [estado, relativo]
	_faltas.text = texto


func _atualizar_posto() -> void:
	_slot_a.visible = false
	_slot_b.visible = false
	_posto.visible = true
	_posto.reduzir_forcado = _posto_reduzir or _parado()
	_posto.definir_ancoras(_ancoras)
	var dados := _aparencia_posto()
	var preset := PostoV1.preset_de(dados)
	var ok := _posto.definir(dados, _posto_digitando, _posto_ligados, preset != "" and PostoV1.colecao_de(preset) != "v2")
	_posto.notification(Node.NOTIFICATION_PAUSED if _posto_pausado else Node.NOTIFICATION_UNPAUSED)
	var canvas := PostoV1.canvas_composicao()
	_folha.custom_minimum_size = Vector2(canvas.x, canvas.y + 24)
	_barba.disabled = str(_aparencia["sexo"]) == "f"
	var estado := "pronto" if ok else "sem pose de costas para esta aparência"
	var colecao := PostoV1.rotulo_colecao(preset) if preset != "" else "fallback frontal"
	_posto_nota.text = "Aparência atual · %s. %s. Quadro %s. Os 10 defaults legados continuam no V1 e no V2A. O V2 cobre as 72 geometrias quando o arquivo fecha. Sem pose válida, o laboratório não troca por outro preset." % [
		colecao,
		estado,
		_posto.quadro_atual() if ok else "—",
	]
	_quadro_posto_mostrado = _posto.quadro_atual()
	_status.text = "Posto · %s · %s · digitando %s · reduzir %s · pausa %s" % [
		preset if preset != "" else "sem preset",
		_quadro_posto_mostrado,
		"sim" if _posto_digitando else "não",
		"sim" if _posto.reduzir_forcado else "não",
		"sim" if _posto_pausado else "não",
	]
	_resolucao.text = "Composição %d×%d · personagem %d×%d · escala ×1" % [
		canvas.x, canvas.y, PostoV1.canvas_personagem().x, PostoV1.canvas_personagem().y,
	]
	var faltas: Array[String] = []
	if preset != "":
		faltas = PostoV1.ausentes(preset)
	var texto := ""
	for item in faltas:
		texto += "ausente  %s\n" % item
	_faltas.text = texto


class Marcas extends Control:
	var sexo := "m"
	var corpo := "medio"
	var altura_id := "medio"
	var escala := 1
	var visivel := true

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if not visivel:
			return
		var mapa: Dictionary = ContratoPersonagem.ancoras(sexo, corpo, altura_id)
		for chave in mapa:
			var ponto: Vector2i = mapa[chave]
			var cor := Paleta.AMARELO
			if str(chave) == "pes":
				cor = Paleta.VERMELHO
			var x := float(ponto.x * escala)
			var y := float(ponto.y * escala)
			draw_line(Vector2(x - 4, y), Vector2(x + 4, y), cor)
			draw_line(Vector2(x, y - 4), Vector2(x, y + 4), cor)


class Quadro extends Control:
	var doll: PaperDoll
	var guia: TextureRect
	var marcas: Marcas
	var titulo: Label

	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		titulo = Label.new()
		titulo.size = Vector2(180, 22)
		titulo.add_theme_font_size_override("font_size", 16)
		add_child(titulo)
		guia = TextureRect.new()
		guia.texture = load("res://assets/art/personagem/paper/template_medio.png")
		guia.texture_filter = TEXTURE_FILTER_NEAREST
		guia.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		guia.stretch_mode = TextureRect.STRETCH_SCALE
		guia.mouse_filter = MOUSE_FILTER_IGNORE
		guia.position = Vector2(0, 24)
		add_child(guia)
		doll = PaperDoll.new()
		doll.position = Vector2(0, 24)
		add_child(doll)
		marcas = Marcas.new()
		marcas.position = Vector2(0, 24)
		add_child(marcas)

	func mostrar(aparencia: Dictionary, ligados: Dictionary, escala: int, guia_ligada: bool, ancoras_ligadas: bool) -> Dictionary:
		var resultado := doll.definir(aparencia, escala, ligados)
		_ajustar_guia(escala)
		guia.visible = guia_ligada
		marcas.sexo = str(aparencia.get("sexo", "m"))
		marcas.corpo = str(aparencia.get("corpo", "medio"))
		marcas.altura_id = str(aparencia.get("altura", "medio"))
		marcas.escala = escala
		marcas.visivel = ancoras_ligadas
		marcas.queue_redraw()
		return resultado

	func _ajustar_guia(escala: int) -> void:
		var w := ContratoPersonagem.largura() * escala
		var h := ContratoPersonagem.altura() * escala
		guia.size = Vector2(w, h)
		marcas.size = Vector2(w, h)
		custom_minimum_size = Vector2(w, h + 24)


class MarcaCaminhada extends Control:
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		size = Vector2(8, 8)

	func _draw() -> void:
		draw_line(Vector2(-6, 0), Vector2(6, 0), Paleta.AMARELO, 1.0)
		draw_line(Vector2(0, -6), Vector2(0, 6), Paleta.AMARELO, 1.0)
