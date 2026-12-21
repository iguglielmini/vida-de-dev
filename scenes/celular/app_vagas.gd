extends AppCelular
## Linkadão V1: o app de vagas do celular.
## Cuida só da navegação e do estado da tela (aba, busca, filtros, lista ou detalhe).
## Dados e textos: CatalogoLinkadao. Regras de apresentação e filtros: Linkadao.
## Candidatura, teste, entrevista e proposta: ProcessoSeletivo e Contratacao, pelo Linkadao.
## Peças visuais: ui/linkadao/.

const CENA_TESTE := "res://scenes/teste/teste_tecnico.tscn"
const CENA_ENTREVISTA := "res://scenes/entrevista/entrevista.tscn"
const ALTURA_BARRA := 26.0
const LARGURA_ITEM := LARGURA - 14.0

var _aba := "vagas"
var _filtros: Dictionary = {}
var _busca := ""
var _primeiro: Control
var _tela_lista: Control
var _aba_vagas: Button
var _aba_candidaturas: Button
var _ponto_novas: Label
var _campo_busca: LineEdit
var _botao_filtros: Button
var _lista_rolagem: ScrollContainer
var _lista: VBoxContainer
var _vazio: VBoxContainer
var _texto_vazio: Label
var _painel_filtros: PainelFiltrosLinkadao
var _detalhe: DetalheOportunidade
var _cartoes: Dictionary = {}


func titulo() -> String:
	return "LINKADÃO"


func marca() -> Texture2D:
	return EstiloLinkadao.textura("marca")


func subtitulo() -> String:
	var s := Game.state
	var novas := GeradorVagas.novas_hoje(s)
	var texto := "%s · %d vagas" % [s.nome, s.vagas.size()]
	return texto + (" · %d novas" % novas if novas > 0 else "")


func montar() -> void:
	clip_contents = true
	_tela_lista = Control.new()
	_tela_lista.name = "TelaLista"
	_tela_lista.size = Vector2(LARGURA, ALTURA)
	add_child(_tela_lista)
	_montar_barra()
	_lista_rolagem = ScrollContainer.new()
	_lista_rolagem.name = "Lista"
	_lista_rolagem.position = Vector2(0, ALTURA_BARRA + 4)
	_lista_rolagem.size = Vector2(LARGURA, ALTURA - ALTURA_BARRA - 4)
	_lista_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lista_rolagem.follow_focus = true
	_tela_lista.add_child(_lista_rolagem)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 4)
	_lista_rolagem.add_child(_lista)
	_montar_vazio()
	recarregar()
	EstiloLinkadao.entrar(_tela_lista)


func primeiro_foco() -> Control:
	return _primeiro if _primeiro else _campo_busca


## Esc e o botão de voltar do celular: fecha filtros, depois o detalhe; só então sai do app.
func voltar() -> bool:
	if _painel_filtros:
		_fechar_filtros()
		return true
	if _detalhe:
		fechar_detalhe()
		return true
	return false


# ---------- Lista ----------

func recarregar() -> void:
	for filho in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	_cartoes.clear()
	_primeiro = null
	var s := Game.state
	var total_candidaturas := s.candidaturas.size()
	_aba_vagas.text = "%s %d" % [CatalogoLinkadao.texto("abas.vagas", "Vagas"), s.vagas.size()]
	_aba_candidaturas.text = "%s %d" % [CatalogoLinkadao.texto("abas.candidaturas", "Candidaturas"), total_candidaturas]
	var n := Linkadao.filtros_ativos(_filtros)
	_botao_filtros.text = CatalogoLinkadao.texto("filtros.titulo", "Filtros") + (" %d" % n if n > 0 else "")
	_botao_filtros.theme_type_variation = "Primario" if n > 0 else ""
	if _aba == "vagas":
		for v in Linkadao.filtrar(s, _filtros, _busca):
			var cartao := CartaoOportunidade.new()
			cartao.name = "Vaga_" + str(v["id"])
			cartao.configurar(Linkadao.oportunidade(s, v), Linkadao.estado(s, v["id"]), LARGURA_ITEM)
			cartao.pressed.connect(abrir_detalhe.bind(str(v["id"])))
			_lista.add_child(cartao)
			_cartoes[str(v["id"])] = cartao
			if _primeiro == null:
				_primeiro = cartao
		var sem_feed := s.vagas.is_empty()
		_mostrar_vazio(_cartoes.is_empty(), CatalogoLinkadao.texto("vazio.feed" if sem_feed else "vazio.filtro"), not sem_feed)
	else:
		for c in Linkadao.candidaturas(s):
			var linha := LinhaCandidatura.new()
			linha.name = "Candidatura_" + str(c["id"])
			linha.configurar(c, LARGURA_ITEM)
			linha.pressed.connect(_ao_tocar_candidatura.bind(c))
			_lista.add_child(linha)
			if _primeiro == null:
				_primeiro = linha
		_mostrar_vazio(s.candidaturas.is_empty(), CatalogoLinkadao.texto("vazio.candidaturas"), false)
	if celular:
		celular.atualizar_cabecalho()


func cartao(vaga_id: String) -> CartaoOportunidade:
	return _cartoes.get(vaga_id)


func cartoes() -> Array:
	return _cartoes.values()


func trocar_aba(aba: String) -> void:
	_aba = aba
	_aba_vagas.set_pressed_no_signal(aba == "vagas")
	_aba_candidaturas.set_pressed_no_signal(aba == "candidaturas")
	_campo_busca.editable = aba == "vagas"
	_botao_filtros.disabled = aba != "vagas"
	recarregar()
	EstiloLinkadao.entrar(_lista_rolagem, Vector2(0, 4))


func buscar(texto: String) -> void:
	_busca = texto
	recarregar()


func aplicar_filtros(filtros: Dictionary) -> void:
	_filtros = filtros.duplicate()
	_fechar_filtros()
	recarregar()
	if _cartoes.is_empty() and not Game.state.vagas.is_empty():
		_popup("sem_resultado")


func filtros() -> Dictionary:
	return _filtros.duplicate()


func limpar_filtros() -> void:
	_filtros.clear()
	_busca = ""
	_campo_busca.text = ""
	recarregar()
	if _primeiro:
		_primeiro.grab_focus()


func _montar_barra() -> void:
	var barra := HBoxContainer.new()
	barra.name = "Barra"
	barra.size = Vector2(LARGURA, ALTURA_BARRA)
	barra.add_theme_constant_override("separation", 6)
	_tela_lista.add_child(barra)
	var grupo := ButtonGroup.new()
	_aba_vagas = _aba_botao("vagas", grupo)
	barra.add_child(_aba_vagas)
	_aba_candidaturas = _aba_botao("candidaturas", grupo)
	barra.add_child(_aba_candidaturas)
	_aba_vagas.set_pressed_no_signal(true)
	# Bolinha verde que pisca quando há vagas novas hoje.
	_ponto_novas = EstiloLinkadao.rotulo("●", 14, Paleta.VERDE)
	_ponto_novas.name = "PontoNovas"
	_ponto_novas.clip_text = false
	_ponto_novas.position = Vector2(-4, -8)
	_ponto_novas.visible = GeradorVagas.novas_hoje(Game.state) > 0
	_aba_vagas.add_child(_ponto_novas)
	_pulsar_novas.call_deferred()
	var busca := HBoxContainer.new()
	busca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	busca.add_theme_constant_override("separation", 2)
	barra.add_child(busca)
	busca.add_child(EstiloLinkadao.icone("busca"))
	_campo_busca = LineEdit.new()
	_campo_busca.name = "Busca"
	_campo_busca.placeholder_text = CatalogoLinkadao.texto("busca", "Buscar")
	_campo_busca.add_theme_font_size_override("font_size", 14)
	_campo_busca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_campo_busca.clear_button_enabled = true
	_campo_busca.text_changed.connect(buscar)
	busca.add_child(_campo_busca)
	_botao_filtros = EstiloLinkadao.botao(CatalogoLinkadao.texto("filtros.titulo", "Filtros"), false, 14)
	_botao_filtros.name = "Filtros"
	_botao_filtros.icon = EstiloLinkadao.textura("icone_filtro")
	_botao_filtros.pressed.connect(abrir_filtros)
	barra.add_child(_botao_filtros)


func _pulsar_novas() -> void:
	EstiloLinkadao.pulsar(_ponto_novas, 0.2, 0.5)


func _aba_botao(aba: String, grupo: ButtonGroup) -> Button:
	var b := EstiloLinkadao.botao(CatalogoLinkadao.texto("abas." + aba, aba), false, 14)
	b.name = "Aba_" + aba
	b.toggle_mode = true
	b.button_group = grupo
	b.add_theme_stylebox_override("pressed", EstiloLinkadao.caixa(Paleta.AMARELO, Paleta.TINTA, 2, 4))
	b.add_theme_stylebox_override("normal", EstiloLinkadao.caixa(Paleta.AZUL_NOITE, Paleta.AZUL, 2, 4))
	b.add_theme_color_override("font_color", Paleta.PAPEL)
	b.add_theme_color_override("font_pressed_color", Paleta.TINTA)
	b.add_theme_color_override("font_hover_pressed_color", Paleta.TINTA)
	b.pressed.connect(trocar_aba.bind(aba))
	return b


func _montar_vazio() -> void:
	_vazio = VBoxContainer.new()
	_vazio.name = "Vazio"
	_vazio.position = Vector2(0, ALTURA_BARRA + 20)
	_vazio.size = Vector2(LARGURA, 140)
	_vazio.alignment = BoxContainer.ALIGNMENT_CENTER
	_vazio.add_theme_constant_override("separation", 6)
	_vazio.visible = false
	_tela_lista.add_child(_vazio)
	var cone := TextureRect.new()
	cone.texture = EstiloLinkadao.textura("vazio_cone")
	cone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cone.custom_minimum_size = Vector2(48, 48)
	cone.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_vazio.add_child(cone)
	_texto_vazio = EstiloLinkadao.rotulo("", 17, Paleta.CINZA_CLARO, true)
	_texto_vazio.name = "TextoVazio"
	_texto_vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_vazio.custom_minimum_size = Vector2(LARGURA - 40, 0)
	_texto_vazio.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_vazio.add_child(_texto_vazio)
	var limpar := EstiloLinkadao.botao(CatalogoLinkadao.texto("filtros.limpar", "Limpar"), true, 15)
	limpar.name = "LimparVazio"
	limpar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	limpar.pressed.connect(limpar_filtros)
	_vazio.add_child(limpar)


func _mostrar_vazio(vazio: bool, texto: String, com_limpar: bool) -> void:
	_vazio.visible = vazio
	_texto_vazio.text = texto
	_vazio.get_node("LimparVazio").visible = com_limpar
	if vazio and com_limpar:
		_primeiro = _vazio.get_node("LimparVazio")


func texto_vazio() -> String:
	return _texto_vazio.text if _vazio.visible else ""


# ---------- Filtros ----------

func abrir_filtros() -> void:
	if _painel_filtros or _aba != "vagas":
		return
	_painel_filtros = PainelFiltrosLinkadao.new()
	_painel_filtros.name = "PainelFiltros"
	add_child(_painel_filtros)
	_painel_filtros.montar(Game.state, _filtros, LARGURA, ALTURA)
	_painel_filtros.aplicado.connect(aplicar_filtros)
	EstiloLinkadao.entrar(_painel_filtros, Vector2(0, 10))
	var foco := _painel_filtros.primeiro_foco()
	if foco:
		foco.grab_focus()


func painel_filtros() -> PainelFiltrosLinkadao:
	return _painel_filtros


func _fechar_filtros() -> void:
	if _painel_filtros:
		_painel_filtros.queue_free()
		_painel_filtros = null
	_botao_filtros.grab_focus()


# ---------- Detalhe ----------

func abrir_detalhe(vaga_id: String) -> void:
	var v := Linkadao.vaga_aberta(Game.state, vaga_id)
	if v.is_empty():
		_popup("vaga_encerrada")
		recarregar()
		return
	if _detalhe:
		_detalhe.queue_free()
	_detalhe = DetalheOportunidade.new()
	_detalhe.name = "Detalhe"
	add_child(_detalhe)
	_detalhe.montar(Linkadao.oportunidade(Game.state, v), Linkadao.estado(Game.state, vaga_id), LARGURA, ALTURA)
	_detalhe.voltar_pedido.connect(fechar_detalhe)
	_detalhe.acao_pedida.connect(executar.bind(vaga_id))
	_tela_lista.visible = false
	EstiloLinkadao.entrar(_detalhe, Vector2(24, 0))
	_detalhe.primeiro_foco().grab_focus()


func detalhe() -> DetalheOportunidade:
	return _detalhe


func fechar_detalhe() -> void:
	if not _detalhe:
		return
	var id := str(_detalhe.oportunidade.get("id", ""))
	_detalhe.queue_free()
	_detalhe = null
	_tela_lista.visible = true
	recarregar()
	EstiloLinkadao.entrar(_tela_lista, Vector2(-24, 0))
	var c := cartao(id)
	if c:
		c.grab_focus()
	elif _primeiro:
		_primeiro.grab_focus()


# ---------- Ações (pelo recrutamento existente) ----------

func executar(acao: String, vaga_id: String) -> void:
	var s := Game.state
	match acao:
		"candidatar":
			var r := Linkadao.candidatar(s, vaga_id)
			if r["ok"]:
				Game.salvar()
				var estado := Linkadao.estado(s, vaga_id)
				if _detalhe:
					_detalhe.atualizar_estado(estado)
					_detalhe.confirmar_envio()
				var c := cartao(vaga_id)
				if c:
					c.atualizar_estado(estado)
					c.confirmar_envio()
				if celular:
					celular.atualizar_cabecalho()
			_popup(r["popup"], int(r["dias"]))
		"teste":
			Game.teste_candidatura = ProcessoSeletivo.situacao(s, vaga_id)["id"]
			Transicao.ir_para(CENA_TESTE)
		"entrevista":
			Game.entrevista_candidatura = ProcessoSeletivo.situacao(s, vaga_id)["id"]
			Transicao.ir_para(CENA_ENTREVISTA)
		"proposta":
			if celular:
				celular.abrir_app("empregos")


func _ao_tocar_candidatura(c: Dictionary) -> void:
	if not Linkadao.vaga_aberta(Game.state, c["vaga"]).is_empty():
		abrir_detalhe(c["vaga"])
		return
	var acao := str(c["estado"].get("acao", ""))
	if not acao.is_empty() and acao != "candidatar":
		executar(acao, c["vaga"])
	else:
		_popup("vaga_encerrada")


func _popup(id: String, dias := 0) -> void:
	var p := CatalogoLinkadao.popup(id)
	if p.is_empty():
		return
	var mensagem := str(p.get("mensagem", ""))
	if mensagem.contains("%d"):
		mensagem = mensagem % dias
	if celular and celular.has_method("mostrar_popup"):
		celular.mostrar_popup(str(p.get("tipo", "informacao")), str(p.get("titulo", "")), mensagem)
