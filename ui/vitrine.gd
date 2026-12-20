class_name Vitrine
extends PanelContainer
## Palco do Novo Jogo: estúdio, FiguraPersonagem, pet e efeitos de apresentação.
## Não altera necessidades, humor, inventário nem o relógio da partida.

const LARGURA := 300.0
const ALTURA := 300.0
const CHAO := 245.0
const PET_X := 168.0

var _cena: Control
var _estudio: TextureRect
var _retrato: RetratoDev
var _figura: FiguraPersonagem
var _pose: PoseContatoNovoJogo
var _pet: TextureRect
var _compositor: CompositorPet
var _fumaca: TextureRect
var _brilho: TextureRect
var _coracao: TextureRect
var _legenda: Label
var _aviso: Label
var _nome_caixa: LineEdit
var _toque: Button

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
	_estudio.position = Vector2(-5, -20)
	_estudio.size = Vector2(310, 341)
	_estudio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cena.add_child(_estudio)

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

	_fumaca = _efeito()
	_brilho = _efeito()
	_coracao = _efeito()
	_coracao.visible = false

	_legenda = Label.new()
	_legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legenda.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_legenda.position = Vector2(8, 268)
	_legenda.size = Vector2(284, 24)
	_legenda.add_theme_color_override("font_color", Paleta.PAPEL)
	_cena.add_child(_legenda)

	_aviso = Label.new()
	_aviso.position = Vector2(8, 36)
	_aviso.size = Vector2(284, 32)
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.add_theme_font_size_override("font_size", 14)
	_aviso.add_theme_color_override("font_color", Paleta.AMARELO)
	_cena.add_child(_aviso)

	_toque = Button.new()
	_toque.flat = true
	_toque.position = Vector2.ZERO
	_toque.size = Vector2(LARGURA, ALTURA - 28)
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
	if _nome_caixa != null:
		_nome_caixa.get_parent().queue_free()
	var caixa := HBoxContainer.new()
	caixa.position = Vector2(10, 8)
	caixa.size = Vector2(280, 28)
	caixa.add_theme_constant_override("separation", 6)
	_cena.add_child(caixa)
	_cena.move_child(caixa, _cena.get_child_count() - 2)
	var r := Label.new()
	r.text = titulo
	r.add_theme_font_size_override("font_size", 16)
	caixa.add_child(r)
	_nome_caixa = LineEdit.new()
	_nome_caixa.text = valor
	_nome_caixa.placeholder_text = exemplo
	_nome_caixa.max_length = 16
	_nome_caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nome_caixa.text_changed.connect(ao_mudar)
	caixa.add_child(_nome_caixa)
	return _nome_caixa


func mostrar(aparencia: Dictionary, pet: Dictionary, legenda: String) -> void:
	cancelar_animacao()
	_aparencia = aparencia.duplicate(true)
	_pet_dados = pet.duplicate(true)
	var com_pet := not pet.is_empty()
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
	_pet.visible = com_pet
	_compositor.visible = false
	var sola := 244.0
	if figura == _figura:
		sola = float(ContratoPersonagem.pes().y)
	var base_y := CHAO - sola
	if com_pet:
		figura.position = Vector2(18, base_y)
		_posicionar_pet(str(pet.get("raca", "")), CHAO)
		_preparar_compositor(pet)
	else:
		figura.position = Vector2((LARGURA - figura.size.x) / 2.0, base_y)
		_pet.texture = null
		_pet.size = CatalogoPets.TAMANHO_SPRITE
		_compositor.visible = false
	if _pet.visible:
		_pet.texture = textura_pet(pet["raca"])
	_legenda.text = legenda
	_posicionar_efeitos()
	_mostrar_efeito_parado()


func apresentar_interacao() -> void:
	if _pet_dados.is_empty():
		return
	_geo = CatalogoNovoJogoV2.geometria_contato(_aparencia)
	_clipe = CatalogoNovoJogoV2.clipe_contato(_pet_dados)
	# A pose de contato ainda não assentou no palco. Sem alinhamento aprovado,
	# a figura frontal permanece e o pet anima sozinho.
	_usa_contato = false
	_tempo = 0.0
	_interagindo = not _reduzir()
	_mostrar_coracao = false
	_coracao.visible = false
	_pose.visible = false
	if CatalogoPaper.combinacao_pronta(_aparencia):
		_figura.visible = true
	if _reduzir():
		_pet.visible = not _pet_dados.is_empty()
		_compositor.visible = false
		_mostrar_efeito_parado()
		return
	_ligar_compositor()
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
	_quadro_pose = ""
	if _compositor != null:
		_compositor.visible = false
	if not _pet_dados.is_empty():
		_pet.visible = true


func usa_pose_contato() -> bool:
	return _usa_contato and _pose.visible


func interagindo() -> bool:
	return _interagindo


func _preparar_compositor(pet: Dictionary) -> void:
	_compositor.definir(str(pet.get("raca", "")), str(pet.get("tipo", "")))
	_compositor.definir_olhando_direita(str(pet.get("tipo", "")) != "gato")
	_alinhar_compositor()


func _ligar_compositor() -> void:
	if _pet_dados.is_empty():
		return
	_pet.visible = false
	_compositor.visible = true
	_alinhar_compositor()
	var tipo := str(_pet_dados.get("tipo", ""))
	if tipo == "peixe":
		_compositor.tocar("nadar")
	elif _interagindo:
		_compositor.tocar("carinho")
	else:
		_compositor.tocar(CatalogoPets.descanso(tipo, _reduzir()))


func _alinhar_compositor() -> void:
	_compositor.position = _pet.position


func _usar_pose_reduzida() -> void:
	_geo = CatalogoNovoJogoV2.geometria_contato(_aparencia)
	_clipe = CatalogoNovoJogoV2.clipe_contato(_pet_dados)
	_usa_contato = _geo != "" and _clipe != ""
	if _usa_contato:
		var clip: Dictionary = CatalogoNovoJogoV2.clipe(_clipe)
		var quadros: Array = clip.get("frames", [])
		var idx := 1 if _clipe != "aquario" and quadros.size() > 1 else 0
		_aplicar_quadro_pose(str(quadros[idx]) if not quadros.is_empty() else "")
		_figura.visible = false
		_retrato.visible = false
	_pet.visible = not _pet_dados.is_empty()
	_compositor.visible = false
	_mostrar_efeito_parado()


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
		_usa_contato = false
		if CatalogoPaper.combinacao_pronta(_aparencia):
			_figura.visible = true
		_pet.visible = false
		_compositor.visible = true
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
		if _clipe != "aquario" and i >= 1 and i <= 3:
			_mostrar_coracao = true
			_coracao.visible = true
	if str(_pet_dados.get("tipo", "")) != "peixe" and i >= 1:
		_compositor.tocar("carinho")


func _aplicar_quadro_pose(nome: String) -> void:
	if nome == "" or nome == _quadro_pose:
		if nome != "":
			_pose.visible = true
		return
	_quadro_pose = nome
	var aquario: Texture2D = null
	if _clipe == "aquario":
		aquario = CatalogoPets.sprite("peixe")
		_compositor.visible = true
		_pet.visible = false
	_pose.mostrar(_aparencia, _geo, nome, aquario)
	_pose.position = Vector2(_pe_dev_contato().x - PoseContatoNovoJogo.PES.x, CHAO - PoseContatoNovoJogo.PES.y)


func _pe_dev_contato() -> Vector2:
	if str(_pet_dados.get("tipo", "")) == "peixe" or _pet_dados.is_empty():
		return Vector2(150, CHAO)
	return Vector2(92, CHAO)


func _posicionar_pet(raca: String, chao_y: float) -> void:
	_pet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if CatalogoPets.sprite_v2(raca):
		_pet.stretch_mode = TextureRect.STRETCH_KEEP
		_pet.size = CatalogoPets.TAMANHO_SPRITE
		_pet.position = Vector2(PET_X, chao_y - CatalogoPets.ANCORA.y)
		_alinhar_compositor()
		return
	_pet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pet.size = CatalogoPets.TAMANHO_FALLBACK_PALCO
	_pet.position = Vector2(160, chao_y - CatalogoPets.TAMANHO_FALLBACK_PALCO.y)


func _efeito() -> TextureRect:
	var no := TextureRect.new()
	no.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	no.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	no.stretch_mode = TextureRect.STRETCH_KEEP
	no.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cena.add_child(no)
	return no


func _posicionar_efeitos() -> void:
	var palco: Dictionary = CatalogoNovoJogoV2.manifesto().get("stage", {})
	var cafe: Array = palco.get("coffee_emitter", [83, 144])
	var estrela: Array = palco.get("star_emitter", [279, 120])
	_fumaca.position = Vector2(float(cafe[0]) - 21.0, float(cafe[1]) - 36.0)
	_fumaca.size = Vector2(32, 32)
	_brilho.position = Vector2(float(estrela[0]) - 17.0, float(estrela[1]) - 36.0)
	_brilho.size = Vector2(24, 24)
	_coracao.size = Vector2(32, 32)
	_coracao.position = _pet.position + Vector2(48, -8)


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
