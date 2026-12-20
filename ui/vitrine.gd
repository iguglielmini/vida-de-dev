class_name Vitrine
extends PanelContainer
## Palco do Novo Jogo: cabeçalho, apresentação e rodapé independentes.
## Não altera necessidades, humor, inventário nem o relógio da partida.

signal sortear_pedido
signal resetar_pedido

const LARGURA := 300.0
const ALTURA := 300.0
const CABECALHO := 32.0
const RODAPE := 28.0
const ESCALA_AQUARIO := 0.82
const TAMANHO_ESTUDIO := Vector2(310, 341)

var _cena: Control
var _estudio: TextureRect
var _retrato: RetratoDev
var _figura: FiguraPersonagem
var _pose: PoseContatoNovoJogo
var _pet: TextureRect
var _compositor: CompositorPet
var _palmas: TextureRect
var _fumaca: TextureRect
var _brilho: TextureRect
var _coracao: TextureRect
var _legenda: Label
var _aviso: Label
var _nome_caixa: LineEdit
var _cabeca_nome: HBoxContainer
var _rodape: HBoxContainer
var _sortear: Button
var _resetar: Button
var _toque: Button
var _zoom: TextureRect

var _aparencia: Dictionary = {}
var _pet_dados: Dictionary = {}
var _interagindo := false
var _tempo := 0.0
var _ambiente := 0.0
var _clipe := ""
var _geo := ""
var _quadro_pose := ""
var _usa_contato := false
var _fumaca_i := 0
var _brilho_i := 0
var _coracao_i := 0
var _fumaca_t := 0.0
var _brilho_t := 0.0
var _coracao_t := 0.0
var _mostrar_coracao := false
var _zoom_rosto := false
var _pet_fixo := Vector2.ZERO
var _tem_pet_fixo := false
var _acoes_aparencia := false
var _chao := 270.0
var _ancoras: Dictionary = {}


func _init() -> void:
	custom_minimum_size = Vector2(LARGURA, ALTURA)
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_theme_stylebox_override("panel", TemaNovoJogoV2.nine("painel"))

	_cena = Control.new()
	_cena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cena.custom_minimum_size = Vector2(LARGURA, ALTURA)
	add_child(_cena)

	_estudio = TextureRect.new()
	_estudio.texture = CatalogoNovoJogoV2.estudio()
	_estudio.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_estudio.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_estudio.stretch_mode = TextureRect.STRETCH_KEEP
	_estudio.size = TAMANHO_ESTUDIO
	_estudio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cena.add_child(_estudio)
	_posicionar_estudio()

	_fumaca = _efeito()
	_brilho = _efeito()

	_retrato = RetratoDev.new()
	_cena.add_child(_retrato)
	_figura = FiguraPersonagem.new()
	_figura.visible = false
	_cena.add_child(_figura)
	_pose = PoseContatoNovoJogo.new()
	_pose.visible = false
	_cena.add_child(_pose)

	_pet = TextureRect.new()
	_pet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pet.stretch_mode = TextureRect.STRETCH_KEEP
	_pet.size = CatalogoPets.TAMANHO_SPRITE
	_pet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cena.add_child(_pet)

	_compositor = CompositorPet.new()
	_compositor.visible = false
	_cena.add_child(_compositor)

	_palmas = TextureRect.new()
	_palmas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_palmas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_palmas.stretch_mode = TextureRect.STRETCH_KEEP
	_palmas.size = Vector2(PoseContatoNovoJogo.LARGURA, PoseContatoNovoJogo.ALTURA)
	_palmas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palmas.visible = false
	_cena.add_child(_palmas)

	_coracao = _efeito()
	_coracao.visible = false

	_zoom = TextureRect.new()
	_zoom.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_zoom.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_zoom.stretch_mode = TextureRect.STRETCH_KEEP
	_zoom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zoom.visible = false
	_cena.add_child(_zoom)

	_legenda = Label.new()
	_legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legenda.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_legenda.position = Vector2(24, ALTURA - RODAPE)
	_legenda.size = Vector2(252, RODAPE - 2)
	_legenda.add_theme_color_override("font_color", Paleta.PAPEL)
	var faixa_legenda := StyleBoxFlat.new()
	faixa_legenda.bg_color = Color("2a1848")
	faixa_legenda.border_color = Color("7a6aa0")
	faixa_legenda.set_border_width_all(1)
	_legenda.add_theme_stylebox_override("normal", faixa_legenda)
	_cena.add_child(_legenda)

	_aviso = Label.new()
	_aviso.position = Vector2(8, CABECALHO + 2)
	_aviso.size = Vector2(284, 28)
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.add_theme_font_size_override("font_size", 14)
	_aviso.add_theme_color_override("font_color", Paleta.AMARELO)
	_cena.add_child(_aviso)

	_rodape = HBoxContainer.new()
	_rodape.position = Vector2(10, ALTURA - RODAPE)
	_rodape.size = Vector2(280, RODAPE - 2)
	_rodape.add_theme_constant_override("separation", 8)
	_rodape.visible = false
	_cena.add_child(_rodape)
	_sortear = Button.new()
	_sortear.text = "Sortear"
	_sortear.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sortear.pressed.connect(func() -> void: sortear_pedido.emit())
	_rodape.add_child(_sortear)
	_resetar = Button.new()
	_resetar.text = "Resetar"
	_resetar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_resetar.pressed.connect(func() -> void: resetar_pedido.emit())
	_rodape.add_child(_resetar)

	_toque = Button.new()
	_toque.flat = true
	_toque.position = Vector2(0, CABECALHO)
	_toque.size = Vector2(LARGURA, ALTURA - CABECALHO - RODAPE)
	_toque.modulate = Color(1, 1, 1, 0)
	_toque.focus_mode = Control.FOCUS_NONE
	_toque.pressed.connect(repetir_interacao)
	_cena.add_child(_toque)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	set_process(true)


func _exit_tree() -> void:
	cancelar_animacao()
	if _compositor != null:
		_compositor.encerrar()


func _process(delta: float) -> void:
	if _reduzir():
		_mostrar_efeito_parado()
		return
	_ambiente += delta
	_avancar_efeito(_fumaca, CatalogoNovoJogoV2.efeito("fumaca"), true, delta, "fumaca")
	_avancar_efeito(_brilho, CatalogoNovoJogoV2.efeito("brilho"), true, delta, "brilho")
	if _mostrar_coracao:
		_coracao_t += delta * 1000.0
		_avancar_coracao()
	if not _interagindo:
		return
	_tempo += delta
	_avancar_interacao()


func campo_nome() -> LineEdit:
	return _nome_caixa


func montar_campo_nome(titulo: String, valor: String, exemplo: String, ao_mudar: Callable) -> LineEdit:
	if _cabeca_nome != null:
		_cabeca_nome.queue_free()
	_cabeca_nome = HBoxContainer.new()
	_cabeca_nome.position = Vector2(8, 2)
	_cabeca_nome.size = Vector2(284, CABECALHO - 4)
	_cabeca_nome.add_theme_constant_override("separation", 6)
	_cena.add_child(_cabeca_nome)
	var r := Label.new()
	r.text = titulo
	r.add_theme_font_size_override("font_size", 16)
	_cabeca_nome.add_child(r)
	_nome_caixa = LineEdit.new()
	_nome_caixa.text = valor
	_nome_caixa.placeholder_text = exemplo
	_nome_caixa.max_length = 16
	_nome_caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nome_caixa.text_changed.connect(ao_mudar)
	_cabeca_nome.add_child(_nome_caixa)
	return _nome_caixa


func mostrar_acoes_aparencia(ligado: bool) -> void:
	_acoes_aparencia = ligado
	_rodape.visible = ligado
	_legenda.visible = not ligado


func definir_zoom_rosto(ligado: bool) -> void:
	_zoom_rosto = ligado
	_aplicar_zoom()


func mostrar(aparencia: Dictionary, pet: Dictionary, legenda: String) -> void:
	cancelar_animacao()
	_aparencia = aparencia.duplicate(true)
	_pet_dados = pet.duplicate(true)
	_tem_pet_fixo = false
	var com_pet := not pet.is_empty()
	var peixe := com_pet and str(pet.get("tipo", "")) == "peixe"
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
	_pose.visible = false
	_palmas.visible = false
	_pet.visible = com_pet and not peixe
	_compositor.visible = false
	_compositor.scale = Vector2.ONE
	_atualizar_ancoras(com_pet and not peixe)
	_posicionar_figura(figura)
	if com_pet and not peixe:
		_posicionar_pet(str(pet.get("raca", "")))
		_preparar_compositor(pet)
	else:
		_pet.texture = null
		_pet.size = CatalogoPets.TAMANHO_SPRITE
		_compositor.visible = false
	if _pet.visible:
		_pet.texture = textura_pet(pet["raca"])
	_legenda.text = legenda
	_posicionar_efeitos()
	_mostrar_efeito_parado()
	_aplicar_zoom()


func apresentar_interacao() -> void:
	if _pet_dados.is_empty():
		return
	_geo = CatalogoNovoJogoV2.geometria_contato(_aparencia)
	_clipe = CatalogoNovoJogoV2.clipe_contato(_pet_dados)
	_usa_contato = _pode_contato()
	_tempo = 0.0
	_interagindo = not _reduzir()
	_mostrar_coracao = false
	_coracao.visible = false
	_pose.visible = false
	_palmas.visible = false
	_quadro_pose = ""
	_tem_pet_fixo = false
	if CatalogoPaper.combinacao_pronta(_aparencia):
		_figura.visible = not _usa_contato
	if _reduzir():
		if _usa_contato:
			_usar_pose_reduzida()
		else:
			_pet.visible = not _pet_dados.is_empty() and str(_pet_dados.get("tipo", "")) != "peixe"
			_compositor.visible = str(_pet_dados.get("tipo", "")) == "peixe" and _usa_contato
			_mostrar_efeito_parado()
		return
	if _usa_contato:
		_figura.visible = false
		_retrato.visible = false
		_fixar_pet_contato()
		_avancar_interacao()
		return
	_ligar_compositor_fallback()
	if str(_pet_dados.get("tipo", "")) != "peixe":
		_mostrar_coracao = true
		_coracao.visible = true
		_coracao_t = 0.0


func repetir_interacao() -> void:
	if _pet_dados.is_empty():
		return
	apresentar_interacao()


func cancelar_animacao() -> void:
	_interagindo = false
	_tempo = 0.0
	_mostrar_coracao = false
	_coracao.visible = false
	_pose.visible = false
	_palmas.visible = false
	_quadro_pose = ""
	_usa_contato = false
	_tem_pet_fixo = false
	_compositor.scale = Vector2.ONE
	if _compositor != null:
		_compositor.visible = false
	if not _pet_dados.is_empty() and str(_pet_dados.get("tipo", "")) != "peixe":
		_pet.visible = true
	elif str(_pet_dados.get("tipo", "")) == "peixe":
		_pet.visible = false


func usa_pose_contato() -> bool:
	return _usa_contato and _pose.visible


func interagindo() -> bool:
	return _interagindo


func aquarios_visiveis() -> int:
	var n := 0
	if _pet.visible and str(_pet_dados.get("tipo", "")) == "peixe":
		n += 1
	if _compositor.visible and str(_pet_dados.get("tipo", "")) == "peixe":
		n += 1
	return n


func retangulo_nome() -> Rect2:
	if _cabeca_nome == null:
		return Rect2()
	return Rect2(_cabeca_nome.position, _cabeca_nome.size)


func retangulo_cabeca() -> Rect2:
	var figura: Control = _figura if _figura.visible else _retrato
	if _pose.visible:
		figura = _pose
	if _zoom.visible:
		return Rect2(_zoom.position, _zoom.size)
	var dy := 0
	if not _aparencia.is_empty():
		dy = CatalogoPaper.deslocamento_cabeca(str(_aparencia.get("altura", "medio")))
	var topo := figura.position.y + 18.0 + float(dy)
	return Rect2(figura.position.x + 28.0, topo, 72.0, 70.0)


func fumaca_na_caneca() -> bool:
	var cafe: Vector2 = _ancoras.get("origem_fumaca_cafe", Vector2.ZERO)
	var base := _fumaca.position + Vector2(_fumaca.size.x * 0.5, _fumaca.size.y)
	return base.distance_to(cafe) <= 2.0


func posicao_fumaca() -> Vector2:
	return _fumaca.position


func fumaca_atras_do_personagem() -> bool:
	return _fumaca.get_index() < _figura.get_index() and _fumaca.get_index() < _retrato.get_index()


func pet_no_chao() -> bool:
	if str(_pet_dados.get("tipo", "")) == "peixe":
		return false
	if _compositor.visible:
		return is_equal_approx(_compositor.position.y + CatalogoPets.ANCORA.y, _chao)
	if _pet.visible:
		return is_equal_approx(_pet.position.y + CatalogoPets.ANCORA.y, _chao)
	return true


func chao_palco() -> float:
	return _chao


func ancora(nome: String) -> Vector2:
	return _ancoras.get(nome, Vector2.ZERO)


func personagem_no_chao() -> bool:
	var figura: Control = _figura if _figura.visible else _retrato
	if _pose.visible:
		return is_equal_approx(_pose.position.y + PoseContatoNovoJogo.PES.y, _chao)
	if figura == _figura:
		return is_equal_approx(_figura.position.y + float(ContratoPersonagem.pes().y), _chao)
	return is_equal_approx(_retrato.position.y + _retrato.size.y, _chao)


func _pode_contato() -> bool:
	if _geo == "" or _clipe == "":
		return false
	if not CatalogoNovoJogoV2.pet_compativel_piloto(_pet_dados):
		CatalogoNovoJogoV2.registrar("pet incompatível com o piloto")
		return false
	if _clipe == "aquario":
		return true
	var hold := CatalogoNovoJogoV2.quadro_contato(_clipe)
	var dados := CatalogoNovoJogoV2.quadro_pose(_geo, hold)
	if dados.is_empty() or not dados.has("hand"):
		return false
	var mao: Array = dados["hand"]
	var raca := str(_pet_dados.get("raca", ""))
	var espelhado := _espelhar_pet()
	var cabeca := CatalogoNovoJogoV2.cabeca_pet(raca, 1 if hold.ends_with("01") else 0, espelhado)
	var contato := ContatoPalcoV21B.contact(_pe_dev_contato(), Vector2(float(mao[0]), float(mao[1])), cabeca, false)
	if not bool(contato.get("within_tolerance", false)):
		CatalogoNovoJogoV2.registrar("contato fora da tolerância: %s" % raca)
		return false
	return true


func _espelhar_pet() -> bool:
	var tipo := str(_pet_dados.get("tipo", ""))
	if tipo == "peixe":
		return false
	# Cães nascem à esquerda e gatos à direita. No palco o pet olha o dev à esquerda.
	return CatalogoPets.orientacao(str(_pet_dados.get("raca", ""))) == "direita"


func _preparar_compositor(pet: Dictionary) -> void:
	_compositor.definir(str(pet.get("raca", "")), str(pet.get("tipo", "")))
	_compositor.definir_olhando_direita(false if str(pet.get("tipo", "")) != "peixe" else true)
	_alinhar_compositor()


func _ligar_compositor_fallback() -> void:
	if _pet_dados.is_empty():
		return
	var tipo := str(_pet_dados.get("tipo", ""))
	if tipo == "peixe":
		_pet.visible = false
		_compositor.visible = false
		return
	_pet.visible = false
	_compositor.visible = true
	_compositor.scale = Vector2.ONE
	_alinhar_compositor()
	if _interagindo:
		_compositor.tocar("carinho")
	else:
		_compositor.tocar(CatalogoPets.descanso(tipo, _reduzir()))


func _alinhar_compositor() -> void:
	if _tem_pet_fixo:
		_compositor.position = _pet_fixo
		_pet.position = _pet_fixo
		return
	_compositor.position = _pet.position


func _avancar_interacao() -> void:
	if _clipe == "":
		return
	var clip: Dictionary = CatalogoNovoJogoV2.clipe(_clipe)
	var quadros: Array = clip.get("frames", [])
	var tempos: Array = clip.get("durations_ms", [])
	if quadros.is_empty():
		return
	var total := 0.0
	for ms in tempos:
		total += float(ms)
	var loop := _clipe == "aquario"
	if not loop and _tempo * 1000.0 >= total:
		_interagindo = false
		_pose.visible = false
		_palmas.visible = false
		_usa_contato = false
		if CatalogoPaper.combinacao_pronta(_aparencia):
			_figura.visible = true
		_pet.visible = false
		_compositor.visible = str(_pet_dados.get("tipo", "")) != "peixe"
		_compositor.scale = Vector2.ONE
		_tem_pet_fixo = false
		if _compositor.visible:
			_posicionar_pet(str(_pet_dados.get("raca", "")))
			_compositor.tocar(CatalogoPets.descanso(str(_pet_dados.get("tipo", "")), false))
		_mostrar_coracao = false
		_coracao.visible = false
		return
	var t := fposmod(_tempo * 1000.0, total) if loop else minf(_tempo * 1000.0, total - 0.01)
	var i := 0
	for j in tempos.size():
		if t < float(tempos[j]):
			i = j
			break
		t -= float(tempos[j])
		i = j
	if _usa_contato:
		_aplicar_quadro_pose(str(quadros[i]))
		if _clipe != "aquario" and i >= 1:
			_mostrar_coracao = true
			_coracao.visible = true
	if str(_pet_dados.get("tipo", "")) != "peixe" and i >= 1:
		_compositor.tocar("carinho")


func _aplicar_quadro_pose(nome: String) -> void:
	if nome == "":
		return
	_quadro_pose = nome
	_pose.mostrar(_aparencia, _geo, nome)
	_pose.position = Vector2(_pe_dev_contato().x - PoseContatoNovoJogo.PES.x, _chao - PoseContatoNovoJogo.PES.y)
	_pose.visible = true
	_palmas.texture = _pose.textura_palmas()
	_palmas.position = _pose.position
	_palmas.visible = _palmas.texture != null
	_figura.visible = false
	_retrato.visible = false
	_pet.visible = false
	if _clipe == "aquario":
		_posicionar_aquario(nome)
	else:
		_compositor.visible = true
		_compositor.scale = Vector2.ONE
		_alinhar_compositor()
		_compositor.tocar("carinho")


func _posicionar_aquario(nome: String) -> void:
	var dados := CatalogoNovoJogoV2.quadro_pose(_geo, nome)
	var grips: Array = dados.get("grips", [[49, 106], [81, 106]])
	var esq: Array = grips[0]
	var dir: Array = grips[1]
	var origem := ContatoPalcoV21B.tank_origin(
		_pe_dev_contato(),
		Vector2(float(esq[0]), float(esq[1])),
		Vector2(float(dir[0]), float(dir[1])),
		ESCALA_AQUARIO
	)
	_compositor.definir("peixe", "peixe")
	_compositor.scale = Vector2(ESCALA_AQUARIO, ESCALA_AQUARIO)
	_compositor.position = origem
	_compositor.visible = true
	_compositor.tocar("nadar")
	_pet.visible = false


func _fixar_pet_contato() -> void:
	if _clipe == "aquario":
		_tem_pet_fixo = false
		return
	var hold := CatalogoNovoJogoV2.quadro_contato(_clipe)
	var dados := CatalogoNovoJogoV2.quadro_pose(_geo, hold)
	var mao: Array = dados.get("hand", [140, 192])
	var raca := str(_pet_dados.get("raca", ""))
	var cabeca := CatalogoNovoJogoV2.cabeca_pet(raca, 1 if hold.ends_with("01") else 0, _espelhar_pet())
	var contato := ContatoPalcoV21B.contact(_pe_dev_contato(), Vector2(float(mao[0]), float(mao[1])), cabeca, false)
	_pet_fixo = contato.get("pet_origin", _ancoras.get("posicao_pet", Vector2.ZERO))
	_tem_pet_fixo = true
	_pet.position = _pet_fixo
	_compositor.position = _pet_fixo
	_preparar_compositor(_pet_dados)


func _usar_pose_reduzida() -> void:
	_usa_contato = _pode_contato()
	if _usa_contato:
		var clip: Dictionary = CatalogoNovoJogoV2.clipe(_clipe)
		var hold := str(clip.get("hold", ""))
		if hold == "":
			var quadros: Array = clip.get("frames", [])
			hold = str(quadros[0]) if not quadros.is_empty() else ""
		_fixar_pet_contato()
		_aplicar_quadro_pose(hold)
		_figura.visible = false
		_retrato.visible = false
		_interagindo = false
	_mostrar_efeito_parado()


func _pe_dev_contato() -> Vector2:
	return _ancoras.get("pe_personagem", Vector2(LARGURA * 0.5, _chao))


func _posicionar_pet(raca: String) -> void:
	_pet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if CatalogoPets.sprite_v2(raca):
		_pet.stretch_mode = TextureRect.STRETCH_KEEP
		_pet.size = CatalogoPets.TAMANHO_SPRITE
		_pet.position = _ancoras.get("posicao_pet", Vector2.ZERO)
		_alinhar_compositor()
		return
	_pet.stretch_mode = TextureRect.STRETCH_KEEP
	_pet.size = CatalogoPets.TAMANHO_FALLBACK_PALCO
	var pe: Vector2 = _ancoras.get("pe_pet", Vector2(LARGURA * 0.5, _chao))
	_pet.position = Vector2(pe.x - _pet.size.x * 0.5, pe.y - _pet.size.y)


func _efeito() -> TextureRect:
	var no := TextureRect.new()
	no.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	no.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	no.stretch_mode = TextureRect.STRETCH_KEEP
	no.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cena.add_child(no)
	return no


func _escala_estudio() -> Vector2:
	if TAMANHO_ESTUDIO.x <= 0.0 or TAMANHO_ESTUDIO.y <= 0.0:
		return Vector2.ONE
	return Vector2(_estudio.size.x / TAMANHO_ESTUDIO.x, _estudio.size.y / TAMANHO_ESTUDIO.y)


func _posicionar_estudio() -> void:
	var stage: Dictionary = CatalogoNovoJogoV2.manifesto().get("stage", {})
	var piso := AncorasPalcoNovoJogo.ponto_arte(stage, "floor_anchor", [155, 245])
	var escala := Vector2.ONE
	var chao_ui := Vector2(LARGURA * 0.5, ALTURA - RODAPE - 2.0)
	_estudio.position = AncorasPalcoNovoJogo.origem_estudio(chao_ui, piso, escala)
	_chao = chao_ui.y
	_atualizar_ancoras(false)


func _atualizar_ancoras(com_pet: bool) -> void:
	var stage: Dictionary = CatalogoNovoJogoV2.manifesto().get("stage", {})
	_ancoras = AncorasPalcoNovoJogo.mapa(stage, _estudio.position, _escala_estudio(), com_pet)
	_chao = float(_ancoras["chao_palco"].y)


func _posicionar_figura(figura: Control) -> void:
	var origem: Vector2 = _ancoras.get("posicao_personagem", Vector2.ZERO)
	if figura == _figura:
		figura.position = origem
		return
	var pe := Vector2(figura.size.x * 0.5, figura.size.y)
	var alvo: Vector2 = _ancoras.get("pe_personagem", Vector2(LARGURA * 0.5, _chao))
	figura.position = alvo - pe


func _posicionar_efeitos() -> void:
	var origem_cafe: Vector2 = _ancoras.get("origem_fumaca_cafe", Vector2.ZERO)
	var origem_estrela: Vector2 = _ancoras.get("origem_brilho", Vector2.ZERO)
	_fumaca.size = Vector2(32, 32)
	_fumaca.position = origem_cafe - Vector2(16, 32)
	_brilho.size = Vector2(24, 24)
	_brilho.position = origem_estrela - Vector2(12, 12)
	_coracao.size = Vector2(32, 32)
	_coracao.position = _pet.position + Vector2(48, -8)


func _aplicar_zoom() -> void:
	_zoom.visible = false
	if not _zoom_rosto:
		if CatalogoPaper.combinacao_pronta(_aparencia) and not _usa_contato:
			_figura.visible = true
		return
	if not CatalogoPaper.combinacao_pronta(_aparencia):
		return
	var montagem := PaperDoll.montar(_aparencia)
	var img: Image = montagem.get("imagem", null)
	if img == null:
		return
	var dy := CatalogoPaper.deslocamento_cabeca(str(_aparencia.get("altura", "medio")))
	var y0 := clampi(8 + dy, 0, 80)
	var recorte := img.get_region(Rect2i(16, y0, 96, 112))
	recorte.resize(192, 224, Image.INTERPOLATE_NEAREST)
	_zoom.texture = ImageTexture.create_from_image(recorte)
	_zoom.size = Vector2(192, 224)
	_zoom.position = Vector2((LARGURA - 192.0) / 2.0, CABECALHO + 4.0)
	_zoom.visible = true
	_figura.visible = false
	_retrato.visible = false


func _avancar_efeito(no: TextureRect, clip: Dictionary, _loop: bool, delta: float, chave: String) -> void:
	if clip.is_empty():
		return
	var tempos: Array = clip.get("durations_ms", [])
	var quadros: Array = clip.get("frames", [])
	if chave == "fumaca":
		_fumaca_t += delta * 1000.0
		while _fumaca_i < tempos.size() and _fumaca_t >= float(tempos[_fumaca_i]):
			_fumaca_t -= float(tempos[_fumaca_i])
			_fumaca_i = (_fumaca_i + 1) % quadros.size()
		no.texture = CatalogoNovoJogoV2.textura(str(quadros[_fumaca_i]))
	else:
		_brilho_t += delta * 1000.0
		while _brilho_i < tempos.size() and _brilho_t >= float(tempos[_brilho_i]):
			_brilho_t -= float(tempos[_brilho_i])
			_brilho_i = (_brilho_i + 1) % quadros.size()
		no.texture = CatalogoNovoJogoV2.textura(str(quadros[_brilho_i]))
	no.visible = true


func _avancar_coracao() -> void:
	var clip := CatalogoNovoJogoV2.efeito("coracao")
	var tempos: Array = clip.get("durations_ms", [])
	var quadros: Array = clip.get("frames", [])
	if quadros.is_empty():
		return
	var total := 0.0
	for ms in tempos:
		total += float(ms)
	if _coracao_t >= total:
		_coracao.visible = false
		_mostrar_coracao = false
		_coracao_t = 0.0
		_coracao_i = 0
		return
	var t := _coracao_t
	var i := 0
	for j in tempos.size():
		if t < float(tempos[j]):
			i = j
			break
		t -= float(tempos[j])
	_coracao.texture = CatalogoNovoJogoV2.textura(str(quadros[i]))
	_coracao.visible = true


func _mostrar_efeito_parado() -> void:
	var fumaca := CatalogoNovoJogoV2.efeito("fumaca")
	var brilho := CatalogoNovoJogoV2.efeito("brilho")
	if not fumaca.is_empty():
		_fumaca.texture = CatalogoNovoJogoV2.textura(str(fumaca["frames"][0]))
	if not brilho.is_empty():
		_brilho.texture = CatalogoNovoJogoV2.textura(str(brilho["frames"][0]))
	_fumaca.visible = true
	_brilho.visible = true
	_coracao.visible = false


func _reduzir() -> bool:
	if not is_inside_tree():
		return false
	var configs := get_node_or_null("/root/Settings")
	if configs == null:
		return false
	return bool(configs.get("reduzir_movimento"))


static func textura_pet(raca: String) -> Texture2D:
	return CatalogoPets.sprite(raca)
