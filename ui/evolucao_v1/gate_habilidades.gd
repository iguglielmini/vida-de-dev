class_name GateHabilidades
extends Control
## "Defina suas habilidades": distribuição obrigatória dos pontos da origem, logo depois
## da chegada na quitinete (concluída ou pulada). Fica sobre a própria casa escurecida.
## Relógio parado e gameplay bloqueado enquanto aberta (a casa cuida disso).
##
## Cada "+" abre uma confirmação; só depois dela o ponto vira permanente, pelo domínio
## (Game.atribuir_ponto → Progressao). Não há "−", restaurar ou voltar. "Começar carreira"
## só funciona com todos os pontos da origem distribuídos.
## Coordenadas do layout do pacote (layout.json → "inicial"), em pixels lógicos 844×390.

signal concluido

const PAINEL := Rect2(26, 18, 792, 354)
const CABECALHO := Rect2(20, 16, 752, 30)
const PERSONAGEM := Rect2(20, 54, 174, 166)
const ORIGEM := Rect2(20, 226, 174, 68)
const SALDO := Rect2(204, 54, 568, 26)
const GRUPO_HARD := Rect2(204, 86, 280, 208)
const GRUPO_PESSOAL := Rect2(492, 86, 280, 208)
const AVISO_RECT := Rect2(20, 303, 511, 30)
const COMECAR := Rect2(541, 303, 231, 30)
const LINHA_TOPO := 36.0
const LINHA_PASSO := 34.0
const LINHA_ALTURA := 30.0

var _painel: Control
var _saldo: Label
var _aviso: Label
var _comecar: Button
var _linhas: Dictionary = {}
var _modal: Control
var _pedido := {}
var _figura: FiguraPersonagem


func _ready() -> void:
	name = "GateHabilidades"
	# A mobília e os moradores usam z_index pelo pé (até ~390) e o HUD usa 400; a pausa e o
	# fim do dia usam 410. A distribuição fica entre eles: cobre a casa, a pausa continua por cima.
	z_index = 405
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var escurecer := ColorRect.new()
	escurecer.name = "Escurecer"
	escurecer.color = Color(TemaCelularV4.FUNDO, 0.7)
	escurecer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	escurecer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(escurecer)
	_montar()
	atualizar()
	_focar_inicio.call_deferred()


func _montar() -> void:
	var s := Game.state
	_painel = Panel.new()
	_painel.name = "Painel"
	_painel.position = PAINEL.position
	_painel.size = PAINEL.size
	_painel.add_theme_stylebox_override("panel", TemaEvolucao.caixa("moldura_inicial"))
	add_child(_painel)

	var cab := HBoxContainer.new()
	cab.name = "Cabecalho"
	_colocar(cab, CABECALHO)
	cab.add_theme_constant_override("separation", 10)
	var marca := TextureRect.new()
	marca.texture = TemaEvolucao.icone("level_up")
	marca.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	marca.custom_minimum_size = Vector2(28, 28)
	marca.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	marca.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cab.add_child(marca)
	cab.add_child(TemaEvolucao.rotulo("EVOLUÇÃO", 24, TemaCelularV4.OURO))
	cab.add_child(TemaEvolucao.rotulo("|", 24, TemaCelularV4.LILAS))
	var titulo := TemaEvolucao.rotulo("Defina suas habilidades", 24, TemaCelularV4.CREME)
	titulo.name = "Titulo"
	cab.add_child(titulo)

	# Personagem real (Paper Doll) com os pés no fundo da caixa.
	var caixa_personagem := Panel.new()
	caixa_personagem.name = "Personagem"
	_colocar(caixa_personagem, PERSONAGEM)
	caixa_personagem.clip_contents = true
	caixa_personagem.add_theme_stylebox_override("panel", TemaEvolucao.caixa("grupo_pessoal"))
	_figura = FiguraPersonagem.new()
	_figura.name = "Figura"
	_figura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_figura.definir(Aparencia.normalizar(s.personagem))
	caixa_personagem.add_child(_figura)
	_encaixar_figura.call_deferred(caixa_personagem)

	var origem := PanelContainer.new()
	origem.name = "Origem"
	_colocar(origem, ORIGEM)
	origem.add_theme_stylebox_override("panel", TemaEvolucao.caixa("grupo_pessoal", 8))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	origem.add_child(col)
	var dados_origem: Dictionary = Catalogo.ORIGENS.get(s.origem, {})
	var nome_origem := TemaEvolucao.rotulo(str(dados_origem.get("nome", s.origem)), 19, TemaCelularV4.OURO)
	nome_origem.name = "NomeOrigem"
	nome_origem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(nome_origem)
	var nivel := TemaEvolucao.rotulo("Level %d / %d" % [Progressao.level(s), Progressao.MAX_LEVEL], 17, TemaCelularV4.CREME)
	nivel.name = "Level"
	nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(nivel)
	var divida := TemaEvolucao.rotulo(_texto_divida(s), 16, TemaCelularV4.VERDE)
	divida.name = "Divida"
	divida.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	divida.clip_text = true
	col.add_child(divida)

	var pilula := PanelContainer.new()
	pilula.name = "Saldo"
	var largura_pilula := 300.0
	_colocar(pilula, Rect2(SALDO.position + Vector2((SALDO.size.x - largura_pilula) / 2.0, 0), Vector2(largura_pilula, SALDO.size.y)))
	pilula.add_theme_stylebox_override("panel", TemaEvolucao.caixa("botao_ouro", 2))
	_saldo = TemaEvolucao.rotulo("", 20, TemaCelularV4.FUNDO)
	_saldo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pilula.add_child(_saldo)

	_grupo("GrupoHard", GRUPO_HARD, "grupo_hard", "</>  Habilidades técnicas", TemaCelularV4.AZUL, Progressao.HARD)
	_grupo("GrupoPessoal", GRUPO_PESSOAL, "grupo_pessoal", "Atributos pessoais", TemaCelularV4.LILAS, Progressao.PESSOAIS)

	_aviso = TemaEvolucao.rotulo(TemaEvolucao.AVISO, 16, TemaCelularV4.CREME)
	_aviso.name = "Aviso"
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_colocar(_aviso, AVISO_RECT)

	_comecar = Button.new()
	_comecar.name = "Comecar"
	_comecar.text = "Começar carreira"
	_comecar.icon = load("res://assets/art/ui/celular_v4/glifos/maleta.png")
	_comecar.add_theme_constant_override("icon_max_width", 20)
	_comecar.add_theme_font_size_override("font_size", 19)
	TemaEvolucao.aplicar_botao(_comecar, true)
	_colocar(_comecar, COMECAR)
	_comecar.pressed.connect(_ao_comecar)


func _colocar(no: Control, r: Rect2) -> void:
	no.position = r.position
	no.size = r.size
	_painel.add_child(no)


func _grupo(nome: String, r: Rect2, estilo: String, titulo: String, cor: Color, ids: Array) -> void:
	var caixa := Panel.new()
	caixa.name = nome
	_colocar(caixa, r)
	caixa.add_theme_stylebox_override("panel", TemaEvolucao.caixa(estilo))
	var t := TemaEvolucao.rotulo(titulo.to_upper(), 18, cor)
	t.position = Vector2(12, 6)
	t.size = Vector2(r.size.x - 24, 24)
	caixa.add_child(t)
	for i in ids.size():
		var linha := LinhaAtributo.new(ids[i], LINHA_ALTURA)
		linha.position = Vector2(8, LINHA_TOPO + i * LINHA_PASSO)
		linha.size = Vector2(r.size.x - 16, LINHA_ALTURA)
		linha.pedir.connect(_pedir)
		caixa.add_child(linha)
		_linhas[ids[i]] = linha


func _encaixar_figura(caixa: Control) -> void:
	if not is_instance_valid(_figura):
		return
	# Escala inteira ou meia, para o pixel continuar quadrado; pés no fundo da caixa.
	# O canvas do Paper Doll tem a cabeça perto de y = 24 e os pés em ContratoPersonagem.pes().
	var altura := float(ContratoPersonagem.pes().y - 20)
	var escala := 1.0 if altura <= caixa.size.y - 8.0 else 0.5
	_figura.scale = Vector2(escala, escala)
	var pe := _figura.ancora_pes() * escala
	_figura.position = (Vector2(caixa.size.x / 2.0, caixa.size.y - 6.0) - pe).round()


func _texto_divida(s: GameState) -> String:
	if s.dividas.is_empty():
		return "Sem dívida"
	var d: Dictionary = s.dividas[0]
	return "%s/mês × %d" % [Finance.formatar_curto(int(d["parcela"]), s.moeda), int(d["restantes"])]


func total_inicial() -> int:
	return int(Progressao.ORIGENS.get(Game.state.origem, [1, 0])[1])


## Valores reais do domínio; "+" só ativo quando a regra deixa.
func atualizar() -> void:
	var s := Game.state
	var livres := Progressao.saldo(s, Progressao.POOL_LIVRES)
	_saldo.text = "Pontos disponíveis: %d / %d" % [livres, total_inicial()]
	for id in _linhas:
		(_linhas[id] as LinhaAtributo).atualizar(Progressao.valor(s, id), Progressao.pode_atribuir(s, id, Progressao.POOL_LIVRES))
	_comecar.disabled = not Progressao.pode_comecar(s)
	_comecar.focus_mode = Control.FOCUS_NONE if _comecar.disabled else Control.FOCUS_ALL


func _focar_inicio() -> void:
	if not is_inside_tree():
		return
	if not _comecar.disabled:
		_comecar.grab_focus()
		return
	for id in Progressao.TODOS:
		var b: Button = (_linhas[id] as LinhaAtributo).botao()
		if not b.disabled:
			b.grab_focus()
			return


# ---------- Confirmação de cada ponto ----------

func _pedir(id: String) -> void:
	var s := Game.state
	if _modal != null or not Progressao.pode_atribuir(s, id, Progressao.POOL_LIVRES):
		return
	# O ID da operação é fixado aqui; um segundo toque com o mesmo ID não debita de novo.
	_pedido = {"id": id, "operacao": Progressao.proxima_operacao(s)}
	_modal = _montar_modal(id)
	add_child(_modal)


func _montar_modal(id: String) -> Control:
	var s := Game.state
	var modal := Control.new()
	modal.name = "Confirmacao"
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	var fundo := ColorRect.new()
	fundo.color = Color(TemaCelularV4.FUNDO, 0.55)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.add_child(fundo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.add_child(centro)
	var caixa := PanelContainer.new()
	caixa.name = "Caixa"
	caixa.add_theme_stylebox_override("panel", TemaEvolucao.caixa("moldura_inicial", 18))
	caixa.custom_minimum_size = Vector2(420, 0)
	centro.add_child(caixa)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	caixa.add_child(col)
	var nome := str(Progressao.NOMES[id])
	var valor := Progressao.valor(s, id)
	col.add_child(TemaEvolucao.rotulo("Atribuir 1 ponto em %s?" % nome, 22, TemaCelularV4.OURO))
	var corpo := TemaEvolucao.rotulo("%s vai de %d para %d. %s" % [nome, valor, valor + 1, TemaEvolucao.AVISO], 17, TemaCelularV4.CREME)
	corpo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	corpo.custom_minimum_size = Vector2(380, 0)
	col.add_child(corpo)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_END
	linha.add_theme_constant_override("separation", 10)
	col.add_child(linha)
	var cancelar := Button.new()
	cancelar.name = "Cancelar"
	cancelar.text = "Cancelar"
	cancelar.custom_minimum_size = Vector2(130, 32)
	cancelar.add_theme_font_size_override("font_size", 18)
	TemaEvolucao.aplicar_botao(cancelar, false)
	cancelar.pressed.connect(cancelar_pedido)
	linha.add_child(cancelar)
	var ok := Button.new()
	ok.name = "Confirmar"
	ok.text = "Atribuir"
	ok.icon = TemaEvolucao.icone("confirmar")
	ok.expand_icon = true
	ok.add_theme_constant_override("icon_max_width", 18)
	ok.custom_minimum_size = Vector2(150, 32)
	ok.add_theme_font_size_override("font_size", 18)
	TemaEvolucao.aplicar_botao(ok, true)
	ok.pressed.connect(confirmar_pedido)
	linha.add_child(ok)
	cancelar.focus_neighbor_right = cancelar.get_path_to(ok)
	ok.focus_neighbor_left = ok.get_path_to(cancelar)
	ok.call_deferred("grab_focus")
	return modal


func confirmacao_aberta() -> bool:
	return _modal != null


func confirmacao() -> Control:
	return _modal


func cancelar_pedido() -> void:
	var id := str(_pedido.get("id", ""))
	_fechar_modal()
	_devolver_foco(id)


## Grava a operação pelo domínio. Se o save falhar, o ponto não aparece atribuído.
func confirmar_pedido() -> void:
	if _pedido.is_empty():
		return
	var id := str(_pedido["id"])
	var ok := Game.atribuir_ponto(id, Progressao.POOL_LIVRES, str(_pedido["operacao"]))
	_fechar_modal()
	_mostrar_erro("" if ok else "Não deu para salvar. O ponto não foi atribuído.")
	atualizar()
	_devolver_foco(id)


## Erro de gravação aparece no lugar do aviso, em coral; sem erro, o aviso volta.
func _mostrar_erro(texto: String) -> void:
	_aviso.text = TemaEvolucao.AVISO if texto == "" else texto
	_aviso.add_theme_color_override("font_color", TemaCelularV4.CREME if texto == "" else TemaCelularV4.CORAL)


func _fechar_modal() -> void:
	_pedido = {}
	if _modal:
		_modal.queue_free()
		_modal = null


func _devolver_foco(id: String) -> void:
	if _linhas.has(id) and not (_linhas[id] as LinhaAtributo).botao().disabled:
		(_linhas[id] as LinhaAtributo).botao().grab_focus()
	else:
		_focar_inicio()


func _ao_comecar() -> void:
	if not Game.comecar_carreira():
		_mostrar_erro("Não deu para salvar. Tente de novo." if Progressao.pode_comecar(Game.state) else "")
		atualizar()
		return
	concluido.emit()


## Esc fecha só a confirmação. Sem ela, a distribuição não tem saída: Esc não faz nada.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _modal != null:
			cancelar_pedido()
		get_viewport().set_input_as_handled()


func linha(id: String) -> LinhaAtributo:
	return _linhas.get(id)


func botao_comecar() -> Button:
	return _comecar


func texto_saldo() -> String:
	return _saldo.text
