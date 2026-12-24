extends AppCelular
## Linkadão V4 (candidato a aceite em janela real). Ocupa o painel esquerdo inteiro
## (584×354) com cabeçalho, abas, busca e filtro e rodapé fixos, e um único scroll
## vertical por conteúdo. As faixas vêm de TemaCelularV4.PAINEL_*, medidas no interior
## real do painel.png (cantos chanfrados incluídos), não no retângulo do manifesto.
## Telas: Vagas, Detalhe da vaga, Candidaturas e Detalhe da candidatura, no mesmo painel.
## Regras e dados vêm de Linkadao, ProcessoSeletivo e Contratacao. Nada aqui cria
## candidatura fora de Linkadao.candidatar, nem histórico, nem RNG.

const CENA_TESTE := "res://scenes/teste/teste_tecnico.tscn"
const CENA_ENTREVISTA := "res://scenes/entrevista/entrevista.tscn"
const PASTA_GLIFOS := "res://assets/art/ui/celular_v4/glifos/"
const CABECALHO := TemaCelularV4.PAINEL_CABECALHO
const ABAS := TemaCelularV4.PAINEL_ABAS
const BUSCA := TemaCelularV4.PAINEL_BUSCA
const LISTA := TemaCelularV4.PAINEL_LISTA
const DETALHE := TemaCelularV4.PAINEL_DETALHE
const RODAPE := TemaCelularV4.PAINEL_RODAPE
const ALTURA_CARD_VAGA := 58.0
const ALTURA_CARD_CANDIDATURA := 54.0
const ALTURA_CONTROLE := 24.0
const GAP := 5
const TODOS := "todos"
const OUTROS := "outros"

var _modo := "vagas" # vagas, candidaturas, detalhe_vaga, detalhe_candidatura
var _aba := "vagas"
var _filtros: Dictionary = {}
var _busca := ""
var _busca_candidaturas := ""
var _status := TODOS
var _vaga_aberta := ""
var _candidatura_aberta := ""
var _rolagem := {"vagas": 0, "candidaturas": 0}

var _contador: Label
var _aba_vagas: Button
var _aba_candidaturas: Button
var _barra: HBoxContainer
var _campo_busca: LineEdit
var _botao_filtros: Button
var _seletor_status: OptionButton
var _lista_rolagem: ScrollContainer
var _lista: VBoxContainer
var _vazio: VBoxContainer
var _texto_vazio: Label
var _cta_vazio: Button
var _detalhe_rolagem: ScrollContainer
var _detalhe_corpo: VBoxContainer
var _voltar: Button
var _acao: Button
var _painel_filtros: PainelFiltrosLinkadao
var _cartoes: Dictionary = {}
var _cards_candidatura: Dictionary = {}
## Evento do jogo chegou com o dedo/mouse apertado na lista: remontar agora apagaria o
## card sob o ponteiro e perderia o clique. A remontagem espera o ponteiro soltar.
var _recarga_pendente := false


func painel_cheio() -> bool:
	return true


func _ready() -> void:
	size = Vector2(584, 354)
	montar()


func titulo() -> String:
	return "LINKADÃO"


func marca() -> Texture2D:
	return EstiloLinkadao.textura("marca")


func subtitulo() -> String:
	return _texto_contador()


func montar() -> void:
	_montar_cabecalho()
	_montar_abas()
	_montar_barra()
	_montar_lista()
	_montar_detalhe()
	_montar_rodape()
	_aplicar_modo()
	recarregar()


func primeiro_foco() -> Control:
	match _modo:
		"detalhe_vaga", "detalhe_candidatura":
			return _acao if _acao.visible and not _acao.disabled else _voltar
	var cards := _cards_visiveis()
	if not cards.is_empty():
		return cards[0]
	return _campo_busca


## Esc ou Voltar: filtro aberto → detalhe → aba Candidaturas → (painel fecha no celular).
func voltar() -> bool:
	if _painel_filtros:
		_fechar_filtros()
		return true
	match _modo:
		"detalhe_vaga":
			fechar_detalhe()
			return true
		"detalhe_candidatura":
			fechar_detalhe_candidatura()
			return true
		"candidaturas":
			trocar_aba("vagas")
			return true
	return false


func modo() -> String:
	return _modo


func aba() -> String:
	return _aba


# ---------- Montagem ----------

func _montar_cabecalho() -> void:
	var linha := HBoxContainer.new()
	linha.name = "Cabecalho"
	linha.position = CABECALHO.position
	linha.size = CABECALHO.size
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(linha)
	linha.add_child(_glifo("maleta", 20))
	var marca_tex := EstiloLinkadao.textura("marca")
	if marca_tex:
		var m := TextureRect.new()
		m.name = "Marca"
		m.texture = marca_tex
		m.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		m.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		linha.add_child(m)
	else:
		linha.add_child(_rotulo("LINKADÃO", 18, TemaCelularV4.OURO))
	linha.add_child(_rotulo("|", 18, TemaCelularV4.LILAS))
	_contador = _rotulo("", 16, TemaCelularV4.VERDE)
	_contador.name = "Contador"
	_contador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_contador.clip_text = true
	_contador.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	linha.add_child(_contador)
	linha.add_child(_rotulo("</>", 16, TemaCelularV4.LILAS))


func _montar_abas() -> void:
	var linha := HBoxContainer.new()
	linha.name = "Abas"
	linha.position = ABAS.position
	linha.size = ABAS.size
	linha.add_theme_constant_override("separation", 8)
	add_child(linha)
	_aba_vagas = _botao_aba("Vagas", "maleta", "vagas")
	linha.add_child(_aba_vagas)
	_aba_candidaturas = _botao_aba("Candidaturas", "prancheta", "candidaturas")
	linha.add_child(_aba_candidaturas)


func _botao_aba(texto: String, glifo: String, aba_id: String) -> Button:
	var b := Button.new()
	b.name = "Aba_" + aba_id
	b.text = texto
	b.icon = _textura_glifo(glifo)
	b.expand_icon = false
	b.custom_minimum_size = Vector2(160, ALTURA_CONTROLE)
	b.add_theme_font_size_override("font_size", TemaCelularV4.FONTE_CONTROLE)
	b.add_theme_constant_override("icon_max_width", TemaCelularV4.ICONE_BOTAO)
	b.pressed.connect(trocar_aba.bind(aba_id))
	return b


func _montar_barra() -> void:
	_barra = HBoxContainer.new()
	_barra.name = "BuscaFiltro"
	_barra.add_theme_constant_override("separation", 8)
	add_child(_barra)
	_campo_busca = LineEdit.new()
	_campo_busca.name = "Busca"
	_campo_busca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# LineEdit não limita o ícone (sem icon_max_width): o glifo 32 px faria o campo crescer
	# para 36 px. Metade exata (16 px, vizinho mais próximo) mantém o pixel art.
	_campo_busca.right_icon = _glifo_reduzido("busca", 16)
	_campo_busca.clear_button_enabled = true
	_campo_busca.custom_minimum_size = Vector2(0, ALTURA_CONTROLE)
	_campo_busca.add_theme_font_size_override("font_size", TemaCelularV4.FONTE_CONTROLE)
	_campo_busca.add_theme_constant_override("icon_max_width", TemaCelularV4.ICONE_BOTAO)
	_campo_busca.add_theme_stylebox_override("normal", _caixa_campo(TemaCelularV4.AZUL.darkened(0.35)))
	_campo_busca.add_theme_stylebox_override("focus", _caixa_campo(TemaCelularV4.OURO))
	_campo_busca.text_changed.connect(_ao_digitar)
	_barra.add_child(_campo_busca)
	_botao_filtros = Button.new()
	_botao_filtros.name = "Filtros"
	_botao_filtros.icon = _textura_glifo("filtro")
	_botao_filtros.custom_minimum_size = Vector2(130, ALTURA_CONTROLE)
	_botao_filtros.add_theme_font_size_override("font_size", TemaCelularV4.FONTE_CONTROLE)
	_botao_filtros.add_theme_constant_override("icon_max_width", TemaCelularV4.ICONE_BOTAO)
	TemaCelularV4.aplicar(_botao_filtros)
	_botao_filtros.pressed.connect(abrir_filtros)
	_barra.add_child(_botao_filtros)
	_seletor_status = OptionButton.new()
	_seletor_status.name = "Status"
	_seletor_status.custom_minimum_size = Vector2(180, ALTURA_CONTROLE)
	_seletor_status.add_theme_font_size_override("font_size", TemaCelularV4.FONTE_CONTROLE)
	TemaCelularV4.aplicar(_seletor_status)
	_seletor_status.fit_to_longest_item = false
	_seletor_status.clip_text = true
	_seletor_status.item_selected.connect(func(i: int): filtrar_status(str(_seletor_status.get_item_metadata(i))))
	_barra.add_child(_seletor_status)
	# Posição e tamanho depois dos filhos e estilos finais: um contêiner não encolhe sozinho.
	_barra.position = BUSCA.position
	_barra.size = BUSCA.size


func _montar_lista() -> void:
	_lista_rolagem = ScrollContainer.new()
	_lista_rolagem.name = "Lista"
	_lista_rolagem.position = LISTA.position
	_lista_rolagem.size = LISTA.size
	_lista_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lista_rolagem.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	add_child(_lista_rolagem)
	_lista = VBoxContainer.new()
	_lista.name = "Itens"
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", GAP)
	_lista_rolagem.add_child(_lista)
	_vazio = VBoxContainer.new()
	_vazio.name = "Vazio"
	_vazio.position = LISTA.position
	_vazio.size = LISTA.size
	_vazio.alignment = BoxContainer.ALIGNMENT_CENTER
	_vazio.add_theme_constant_override("separation", 10)
	add_child(_vazio)
	_texto_vazio = _rotulo("", 16, TemaCelularV4.CREME)
	_texto_vazio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto_vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_vazio.custom_minimum_size = Vector2(LISTA.size.x - 40, 0)
	_vazio.add_child(_texto_vazio)
	_cta_vazio = Button.new()
	_cta_vazio.name = "CtaVazio"
	_cta_vazio.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_cta_vazio.custom_minimum_size = Vector2(170, ALTURA_CONTROLE)
	_cta_vazio.add_theme_font_size_override("font_size", TemaCelularV4.FONTE_CONTROLE)
	TemaCelularV4.aplicar(_cta_vazio, false, true)
	_cta_vazio.pressed.connect(_ao_cta_vazio)
	_vazio.add_child(_cta_vazio)
	_vazio.visible = false


func _montar_detalhe() -> void:
	_detalhe_rolagem = ScrollContainer.new()
	_detalhe_rolagem.name = "Detalhe"
	_detalhe_rolagem.position = DETALHE.position
	_detalhe_rolagem.size = DETALHE.size
	_detalhe_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_detalhe_rolagem)
	_detalhe_corpo = VBoxContainer.new()
	_detalhe_corpo.name = "Corpo"
	_detalhe_corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detalhe_corpo.add_theme_constant_override("separation", 6)
	_detalhe_rolagem.add_child(_detalhe_corpo)
	_detalhe_rolagem.visible = false


func _montar_rodape() -> void:
	var linha := HBoxContainer.new()
	linha.name = "Rodape"
	linha.position = RODAPE.position
	linha.size = RODAPE.size
	linha.add_theme_constant_override("separation", 12)
	add_child(linha)
	_voltar = Button.new()
	_voltar.name = "Voltar"
	_voltar.icon = _textura_glifo("voltar")
	TemaCelularV4.rodape(_voltar)
	_voltar.pressed.connect(_ao_voltar)
	linha.add_child(_voltar)
	var espaco := Control.new()
	espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	espaco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(espaco)
	_acao = Button.new()
	_acao.name = "Acao"
	TemaCelularV4.rodape(_acao)
	_acao.pressed.connect(_ao_acao)
	linha.add_child(_acao)


# ---------- Estado da tela ----------

func _aplicar_modo() -> void:
	var lista := _modo in ["vagas", "candidaturas"]
	get_node("Abas").visible = lista
	_barra.visible = lista
	_lista_rolagem.visible = lista
	_detalhe_rolagem.visible = not lista
	if not lista:
		_vazio.visible = false
	_aba_vagas.set_pressed_no_signal(_aba == "vagas")
	_aba_candidaturas.set_pressed_no_signal(_aba == "candidaturas")
	TemaCelularV4.aplicar(_aba_vagas, _aba == "vagas")
	TemaCelularV4.aplicar(_aba_candidaturas, _aba == "candidaturas")
	_botao_filtros.visible = _modo == "vagas"
	_seletor_status.visible = _modo == "candidaturas"
	_campo_busca.placeholder_text = "Buscar vagas" if _aba == "vagas" else "Buscar candidaturas"
	_campo_busca.set_block_signals(true)
	_campo_busca.text = _busca if _aba == "vagas" else _busca_candidaturas
	_campo_busca.set_block_signals(false)
	_atualizar_rodape()
	atualizar_cabecalho_proprio()


func _atualizar_rodape() -> void:
	_acao.icon = null
	_acao.disabled = false
	_acao.visible = true
	match _modo:
		"vagas":
			_voltar.text = "Voltar"
			_acao.text = "Fechar painel"
			TemaCelularV4.aplicar(_acao)
		"candidaturas":
			_voltar.text = "Voltar às vagas"
			_acao.text = "Fechar painel"
			TemaCelularV4.aplicar(_acao)
		"detalhe_vaga":
			_voltar.text = "Voltar às vagas"
			var e := Linkadao.estado(Game.state, _vaga_aberta)
			_configurar_acao(e)
			_acao.icon = _textura_glifo("maleta") if str(e.get("acao", "")) == "candidatar" else null
		"detalhe_candidatura":
			_voltar.text = "Voltar às candidaturas"
			var c := ProcessoSeletivo.candidatura(Game.state, _candidatura_aberta)
			var ultima: bool = ProcessoSeletivo.situacao(Game.state, str(c.get("vaga", ""))).get("id", "") == _candidatura_aberta
			var e2: Dictionary = Linkadao.estado(Game.state, str(c.get("vaga", ""))) if ultima else {"acao": "", "texto": ""}
			# Candidatar de novo só pelo detalhe da vaga, com confirmação.
			if str(e2.get("acao", "")) in ["teste", "entrevista", "proposta"]:
				_configurar_acao(e2)
			else:
				_acao.text = "Fechar painel"
				_acao.set_meta("acao", "fechar")
				TemaCelularV4.aplicar(_acao)


## Botão principal do detalhe, a partir do estado real (Linkadao.estado).
func _configurar_acao(e: Dictionary) -> void:
	var acao := str(e.get("acao", ""))
	_acao.set_meta("acao", acao)
	match acao:
		"candidatar":
			_acao.text = "Candidatar-se" if str(e.get("texto", "")).find("novo") < 0 else "Candidatar-se de novo"
			TemaCelularV4.aplicar(_acao, false, true)
		"teste", "entrevista", "proposta":
			_acao.text = str(e.get("texto", "Continuar"))
			TemaCelularV4.aplicar(_acao, false, true)
		_:
			_acao.text = str(e.get("texto", "Indisponível"))
			_acao.disabled = true
			TemaCelularV4.aplicar(_acao)


func atualizar_cabecalho_proprio() -> void:
	if _contador:
		_contador.text = _texto_contador()


func _texto_contador() -> String:
	var s := Game.state
	if s == null:
		return ""
	match _modo:
		"detalhe_vaga":
			return "Detalhes da vaga"
		"detalhe_candidatura":
			return "Detalhes da candidatura"
		"candidaturas":
			var n := s.candidaturas.size()
			return "✦ %d candidatura%s" % [n, "" if n == 1 else "s"]
	var novas := GeradorVagas.novas_hoje(s)
	if novas > 0:
		return "✦ %d vaga%s nova%s" % [novas, "" if novas == 1 else "s", "" if novas == 1 else "s"]
	var total := s.vagas.size()
	return "%d vaga%s aberta%s" % [total, "" if total == 1 else "s", "" if total == 1 else "s"]


# ---------- Lista ----------

## Refaz a lista da aba atual com os dados reais, mantendo filtros, busca e rolagem.
func recarregar() -> void:
	if _modo == "vagas":
		_montar_vagas()
	elif _modo == "candidaturas":
		_montar_candidaturas()
	atualizar_cabecalho_proprio()


func atualizar_por_evento(_nome: String) -> void:
	# Evento do jogo: atualiza sem fechar detalhe nem perder filtro ou posição.
	if _modo in ["vagas", "candidaturas"]:
		if _ponteiro_na_lista():
			_recarga_pendente = true
			set_process(true)
			return
		_recarregar_mantendo_rolagem()
	else:
		_atualizar_rodape()
		atualizar_cabecalho_proprio()


func _recarregar_mantendo_rolagem() -> void:
	_recarga_pendente = false
	var antes := _lista_rolagem.scroll_vertical
	recarregar()
	_restaurar_rolagem(antes)


func _process(_delta: float) -> void:
	if not _recarga_pendente:
		set_process(false)
		return
	if _ponteiro_na_lista():
		return
	set_process(false)
	if _modo in ["vagas", "candidaturas"]:
		_recarregar_mantendo_rolagem()
	else:
		_recarga_pendente = false


## Algum card ou botão da lista está com clique/toque em andamento.
func _ponteiro_na_lista() -> bool:
	for c in _lista.get_children():
		if c is CartaoV4 and (c as CartaoV4).apertado():
			return true
		var ver := c.find_child("VerVaga", true, false)
		if ver is BaseButton and (ver as BaseButton).is_pressed():
			return true
	return false


func _limpar_lista() -> void:
	for filho in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	_cartoes.clear()
	_cards_candidatura.clear()


func _montar_vagas() -> void:
	_recarga_pendente = false
	_limpar_lista()
	var s := Game.state
	var vagas := Linkadao.filtrar(s, _filtros, _busca)
	for v in vagas:
		var card := _card_vaga(Linkadao.oportunidade(s, v), Linkadao.estado(s, str(v["id"])))
		_lista.add_child(card)
		_cartoes[str(v["id"])] = card
	_botao_filtros.text = "Filtros" if Linkadao.filtros_ativos(_filtros) == 0 else "Filtros (%d)" % Linkadao.filtros_ativos(_filtros)
	var vazio := vagas.is_empty()
	if vazio:
		if s.vagas.is_empty():
			_mostrar_vazio(CatalogoLinkadao.texto("vazio.feed", "Nenhuma vaga hoje."), "")
		else:
			_mostrar_vazio(CatalogoLinkadao.texto("vazio.filtro", "Nenhuma vaga com esses filtros."), "Limpar filtros")
	else:
		_vazio.visible = false
	_ligar_foco_lista()


func _montar_candidaturas() -> void:
	_recarga_pendente = false
	_limpar_lista()
	var s := Game.state
	var todas := Linkadao.candidaturas(s)
	_preencher_status(todas)
	var busca := Linkadao._normalizar(_busca_candidaturas)
	var visiveis := 0
	for item in todas:
		var c := ProcessoSeletivo.candidatura(s, str(item["id"]))
		var g := StatusCandidaturaV4.grupo(str(item["etapa"]))
		if _status != TODOS and (g if g != "" else OUTROS) != _status:
			continue
		if not busca.is_empty():
			var alvo := Linkadao._normalizar("%s %s %s" % [item["cargo"], item["empresa"], Linkadao.nome_stack(str(c.get("stack", "")))])
			if alvo.find(busca) < 0:
				continue
		var card := _card_candidatura(item, c)
		_lista.add_child(card)
		_cards_candidatura[str(item["id"])] = card
		visiveis += 1
	if todas.is_empty():
		_mostrar_vazio(CatalogoLinkadao.texto("vazio.candidaturas", "Nenhuma candidatura ainda."), "Ver vagas")
	elif visiveis == 0:
		_mostrar_vazio("Nenhuma candidatura com esse filtro.", "Mostrar todas")
	else:
		_vazio.visible = false
	_ligar_foco_lista()


func _preencher_status(todas: Array) -> void:
	# Só grupos que as regras reais atingiram nesta partida, mais "Outros" se houver etapa neutra.
	var presentes := {}
	for item in todas:
		var g := StatusCandidaturaV4.grupo(str(item["etapa"]))
		presentes[g if g != "" else OUTROS] = true
	_seletor_status.clear()
	_seletor_status.add_item("Todos os status")
	_seletor_status.set_item_metadata(0, TODOS)
	for g in StatusCandidaturaV4.GRUPOS + [OUTROS]:
		if presentes.has(g):
			_seletor_status.add_item(StatusCandidaturaV4.rotulo_grupo(g) if g != OUTROS else "Outros")
			_seletor_status.set_item_metadata(_seletor_status.item_count - 1, g)
	if _status != TODOS and not presentes.has(_status):
		_status = TODOS
	for i in _seletor_status.item_count:
		if str(_seletor_status.get_item_metadata(i)) == _status:
			_seletor_status.select(i)


func _mostrar_vazio(texto: String, cta: String) -> void:
	_texto_vazio.text = texto
	_cta_vazio.text = cta
	_cta_vazio.visible = cta != ""
	_vazio.visible = true


func texto_vazio() -> String:
	return _texto_vazio.text if _vazio.visible else ""


func vazio_visivel() -> bool:
	return _vazio.visible


func _ao_cta_vazio() -> void:
	if _aba == "vagas":
		limpar_filtros()
	elif Game.state.candidaturas.is_empty():
		trocar_aba("vagas")
	else:
		filtrar_status(TODOS)
		buscar("")


func cartao(vaga_id: String) -> Control:
	return _cartoes.get(vaga_id, null)


func cartoes() -> Array:
	return _cartoes.values()


func card_candidatura(id: String) -> Control:
	return _cards_candidatura.get(id, null)


func cards_candidatura() -> Array:
	return _cards_candidatura.values()


func _cards_visiveis() -> Array:
	return _lista.get_children()


func lista_rolagem() -> ScrollContainer:
	return _lista_rolagem


func detalhe_rolagem() -> ScrollContainer:
	return _detalhe_rolagem


func trocar_aba(aba_id: String) -> void:
	if _painel_filtros:
		_fechar_filtros()
	if _modo in ["vagas", "candidaturas"]:
		_rolagem[_modo] = _lista_rolagem.scroll_vertical
	_aba = aba_id
	_modo = aba_id
	_aplicar_modo()
	recarregar()
	_restaurar_rolagem(int(_rolagem.get(_modo, 0)))
	var foco := primeiro_foco()
	if foco:
		foco.grab_focus()


func buscar(texto: String) -> void:
	if _aba == "vagas":
		_busca = texto
	else:
		_busca_candidaturas = texto
	_campo_busca.set_block_signals(true)
	_campo_busca.text = texto
	_campo_busca.set_block_signals(false)
	recarregar()


func _ao_digitar(texto: String) -> void:
	if _aba == "vagas":
		_busca = texto
	else:
		_busca_candidaturas = texto
	recarregar()


func filtrar_status(grupo_id: String) -> void:
	_status = grupo_id
	recarregar()


func status_filtrado() -> String:
	return _status


func opcoes_status() -> Array:
	var r: Array = []
	for i in _seletor_status.item_count:
		r.append(str(_seletor_status.get_item_metadata(i)))
	return r


func aplicar_filtros(filtros_novos: Dictionary) -> void:
	_filtros = filtros_novos.duplicate()
	_fechar_filtros()
	recarregar()
	if Linkadao.filtrar(Game.state, _filtros, _busca).is_empty() and not Game.state.vagas.is_empty():
		_popup("sem_resultado")


func filtros() -> Dictionary:
	return _filtros.duplicate()


func limpar_filtros() -> void:
	_filtros.clear()
	_busca = ""
	_campo_busca.set_block_signals(true)
	_campo_busca.text = ""
	_campo_busca.set_block_signals(false)
	recarregar()


func abrir_filtros() -> void:
	if _painel_filtros or _modo != "vagas":
		return
	_painel_filtros = PainelFiltrosLinkadao.new()
	_painel_filtros.name = "PainelFiltros"
	add_child(_painel_filtros)
	_painel_filtros.position = BUSCA.position
	_painel_filtros.montar(Game.state, _filtros, BUSCA.size.x, LISTA.end.y - BUSCA.position.y)
	_painel_filtros.aplicado.connect(aplicar_filtros)
	EstiloLinkadao.entrar(_painel_filtros, Vector2(0, 8))
	var foco := _painel_filtros.primeiro_foco()
	if foco:
		foco.grab_focus()


func painel_filtros() -> PainelFiltrosLinkadao:
	return _painel_filtros


func _fechar_filtros() -> void:
	if _painel_filtros:
		_painel_filtros.queue_free()
		_painel_filtros = null
	if _botao_filtros.is_visible_in_tree():
		_botao_filtros.grab_focus()


func _restaurar_rolagem(valor: int) -> void:
	# Depois de remontar, a altura só é conhecida no próximo quadro: clamp na posição válida mais próxima.
	_lista_rolagem.scroll_vertical = valor
	_lista_rolagem.set_deferred("scroll_vertical", valor)


func _ligar_foco_lista() -> void:
	var itens := _lista.get_children()
	for i in itens.size():
		var c: Control = itens[i]
		if i > 0:
			c.focus_neighbor_top = c.get_path_to(itens[i - 1])
		else:
			c.focus_neighbor_top = c.get_path_to(_campo_busca)
		if i + 1 < itens.size():
			c.focus_neighbor_bottom = c.get_path_to(itens[i + 1])
		else:
			c.focus_neighbor_bottom = c.get_path_to(_voltar)
		c.focus_entered.connect(func(): _lista_rolagem.ensure_control_visible(c))


# ---------- Cards ----------

func _card_vaga(o: Dictionary, e: Dictionary) -> CartaoV4:
	var card := _card_base(ALTURA_CARD_VAGA)
	card.name = "Vaga_" + str(o["id"])
	card.set_meta("vaga_id", str(o["id"]))
	card.pressed.connect(abrir_detalhe.bind(str(o["id"])))
	var linha: HBoxContainer = card.linha
	linha.add_child(_logo(o))
	linha.add_child(_separador())
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.add_theme_constant_override("separation", 0)
	meio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(meio)
	meio.add_child(_rotulo(str(o["cargo"]), 17, TemaCelularV4.CREME, true))
	var local := "%s · %s" % [str(o["empresa"]), Linkadao.nome_modalidade(str(o["modalidade"]))]
	meio.add_child(_rotulo(local, 15, TemaCelularV4.AZUL, true))
	meio.add_child(_rotulo("</> Stack: %s · %s" % [str(o["stack_nome"]), str(o["nivel_nome"])], 15, TemaCelularV4.CREME, true))
	var direita := VBoxContainer.new()
	direita.custom_minimum_size = Vector2(132, 0)
	direita.alignment = BoxContainer.ALIGNMENT_CENTER
	direita.add_theme_constant_override("separation", 3)
	direita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(direita)
	var salario := _rotulo(str(o["salario_texto"]), 16, TemaCelularV4.OURO)
	salario.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	direita.add_child(salario)
	var situacao := _situacao_vaga(o, e)
	if not situacao.is_empty():
		var chip := _chip(str(situacao["texto"]), situacao["cor"], "")
		chip.size_flags_horizontal = Control.SIZE_SHRINK_END
		direita.add_child(chip)
	# Botão de verdade (antes era um Label pintado): recebe o clique/toque e abre a vaga
	# deste card. STOP: o card não recebe o mesmo clique de novo. Sem foco próprio: o foco
	# de teclado fica no card, que também abre com Enter.
	var ver := Button.new()
	ver.name = "VerVaga"
	ver.text = "Ver vaga ›"
	ver.focus_mode = Control.FOCUS_NONE
	ver.mouse_filter = Control.MOUSE_FILTER_STOP
	ver.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ver.custom_minimum_size = Vector2(88, ALTURA_CONTROLE)
	ver.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ver.set_meta("vaga_id", str(o["id"]))
	TemaCelularV4.aplicar(ver, false, true)
	ver.add_theme_font_size_override("font_size", TemaCelularV4.FONTE_CONTROLE)
	ver.pressed.connect(abrir_detalhe.bind(str(o["id"])))
	linha.add_child(ver)
	return card


## Situação real mostrada no card: estado da candidatura do jogador ou "Nova" (postada hoje).
## Sem concorrência, probabilidade ou badge inventado.
func _situacao_vaga(o: Dictionary, e: Dictionary) -> Dictionary:
	var etapa := str(e.get("etapa", ""))
	if str(e.get("acao", "")) != "candidatar" and str(e.get("texto", "")) != "":
		var g := StatusCandidaturaV4.grupo(etapa)
		return {"texto": str(e["texto"]), "cor": StatusCandidaturaV4.cor(g)}
	if bool(o.get("nova", false)):
		return {"texto": "● Nova", "cor": TemaCelularV4.VERDE}
	return {}


func _card_candidatura(item: Dictionary, c: Dictionary) -> CartaoV4:
	var card := _card_base(ALTURA_CARD_CANDIDATURA)
	card.name = "Candidatura_" + str(item["id"])
	card.set_meta("candidatura_id", str(item["id"]))
	card.pressed.connect(abrir_candidatura.bind(str(item["id"])))
	var linha: HBoxContainer = card.linha
	linha.add_child(_logo({"empresa_id": item.get("empresa_id", ""), "empresa": item["empresa"], "cor": ""}))
	linha.add_child(_separador())
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.add_theme_constant_override("separation", 0)
	meio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(meio)
	meio.add_child(_rotulo(str(item["cargo"]), 17, TemaCelularV4.CREME, true))
	meio.add_child(_rotulo(str(item["empresa"]), 15, TemaCelularV4.AZUL, true))
	var frase := StatusCandidaturaV4.frase(c)
	if frase != "":
		var f := _rotulo(frase, 15, TemaCelularV4.CREME, true)
		f.name = "Frase"
		meio.add_child(f)
	var direita := VBoxContainer.new()
	direita.custom_minimum_size = Vector2(160, 0)
	direita.alignment = BoxContainer.ALIGNMENT_CENTER
	direita.add_theme_constant_override("separation", 3)
	direita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(direita)
	var etapa := str(item["etapa"])
	var g := StatusCandidaturaV4.grupo(etapa)
	var chip := _chip(StatusCandidaturaV4.rotulo_etapa(etapa), StatusCandidaturaV4.cor(g), StatusCandidaturaV4.glifo(g) if g != "" else "prancheta", true)
	chip.name = "Status"
	chip.set_meta("grupo", g)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	direita.add_child(chip)
	var d := StatusCandidaturaV4.data(c)
	if not d.is_empty():
		var linha_data := HBoxContainer.new()
		linha_data.alignment = BoxContainer.ALIGNMENT_CENTER
		linha_data.add_theme_constant_override("separation", 4)
		linha_data.mouse_filter = Control.MOUSE_FILTER_IGNORE
		linha_data.add_child(_glifo("calendario", 14))
		var dt := _rotulo("%s %s" % [d["rotulo"], GameClock.formatar_data_curta(int(d["dia"]))], 15, TemaCelularV4.CREME)
		dt.name = "Data"
		linha_data.add_child(dt)
		direita.add_child(linha_data)
	linha.add_child(_rotulo("›", 22, TemaCelularV4.CREME))
	return card


func _card_base(altura_minima: float) -> CartaoV4:
	# Contêiner clicável: cresce com a quebra de linha e nunca corta o texto.
	return CartaoV4.new(altura_minima)


# ---------- Detalhe da vaga ----------

func abrir_detalhe(vaga_id: String) -> void:
	# Mesmo clique entregue duas vezes (card + botão, mouse + toque): abre uma vez só.
	if _modo == "detalhe_vaga" and _vaga_aberta == vaga_id:
		return
	var v := Linkadao.vaga_aberta(Game.state, vaga_id)
	if v.is_empty():
		_popup("vaga_encerrada")
		recarregar()
		return
	_rolagem["vagas"] = _lista_rolagem.scroll_vertical
	_vaga_aberta = vaga_id
	_modo = "detalhe_vaga"
	_montar_corpo_vaga(Linkadao.oportunidade(Game.state, v))
	_aplicar_modo()
	_detalhe_rolagem.scroll_vertical = 0
	EstiloLinkadao.entrar(_detalhe_rolagem, Vector2(12, 0))
	primeiro_foco().grab_focus()


func detalhe() -> Control:
	return _detalhe_rolagem if _modo in ["detalhe_vaga", "detalhe_candidatura"] else null


func vaga_aberta() -> String:
	return _vaga_aberta if _modo == "detalhe_vaga" else ""


func fechar_detalhe() -> void:
	if _modo != "detalhe_vaga":
		return
	var id := _vaga_aberta
	_vaga_aberta = ""
	_modo = "vagas"
	_aplicar_modo()
	recarregar()
	_restaurar_rolagem(int(_rolagem["vagas"]))
	var c := cartao(id)
	if c:
		c.grab_focus()
	elif primeiro_foco():
		primeiro_foco().grab_focus()


func _limpar_corpo() -> void:
	for filho in _detalhe_corpo.get_children():
		_detalhe_corpo.remove_child(filho)
		filho.queue_free()


func _montar_corpo_vaga(o: Dictionary) -> void:
	_limpar_corpo()
	var topo := _caixa_secao(TemaCelularV4.LILAS)
	topo.name = "Resumo"
	_detalhe_corpo.add_child(topo)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	topo.add_child(col)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	col.add_child(linha)
	linha.add_child(_logo(o))
	linha.add_child(_separador())
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.add_theme_constant_override("separation", 0)
	linha.add_child(meio)
	var cargo := _rotulo(str(o["cargo"]), 18, TemaCelularV4.CREME, true)
	cargo.name = "Cargo"
	meio.add_child(cargo)
	var local := "%s · %s · %s" % [str(o["empresa"]), Linkadao.nome_modalidade(str(o["modalidade"])), str(o["regiao"])]
	var empresa := _rotulo(local, 15, TemaCelularV4.AZUL, true)
	empresa.name = "EmpresaModalidade"
	meio.add_child(empresa)
	var salario := _rotulo(str(o["salario_texto"]), 18, TemaCelularV4.OURO)
	salario.name = "Salario"
	salario.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(salario)
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 4)
	col.add_child(chips)
	chips.add_child(_chip("Contrato: %s" % str(o["contratacao"]).to_upper(), TemaCelularV4.LILAS, "prancheta"))
	chips.add_child(_chip("</> %s" % str(o["stack_nome"]), TemaCelularV4.LILAS, ""))
	chips.add_child(_chip(str(o["nivel_nome"]), TemaCelularV4.LILAS, ""))
	if str(o.get("escala", "")) != "":
		chips.add_child(_chip(str(o["escala"]), TemaCelularV4.LILAS, ""))

	# "Na prática: ..." é o alerta satírico da vaga (Linkadao.oportunidade junta tudo em
	# desvantagens); aqui ele sai dos pontos negativos e vai para o bloco de alertas.
	var prefixo_alerta := CatalogoLinkadao.texto("detalhe.na_pratica", "Na prática: ")
	var negativos: Array = []
	var alertas: Array = []
	for d in o.get("desvantagens", []):
		(alertas if str(d).begins_with(prefixo_alerta) else negativos).append(str(d))
	var pros_contras := HBoxContainer.new()
	pros_contras.name = "BeneficiosENegativos"
	pros_contras.add_theme_constant_override("separation", 6)
	_detalhe_corpo.add_child(pros_contras)
	pros_contras.add_child(_bloco_lista("Benefícios", "positivo", o.get("vantagens", []), TemaCelularV4.VERDE, "◆", "Beneficios"))
	pros_contras.add_child(_bloco_lista("Pontos negativos", "negativo", negativos, TemaCelularV4.CORAL, "◆", "Negativos"))
	var requisitos: Array = []
	if str(o.get("requisito", "")) != "":
		requisitos.append(str(o["requisito"]))
	for d in o.get("descricao", []):
		if str(d) != str(o.get("requisito", "")):
			requisitos.append(str(d))
	requisitos.append(CatalogoLinkadao.texto("detalhe.teste", "Teste técnico: %d perguntas, mínimo %d%%.") % [int(o["perguntas"]), int(o["nota_minima"])])
	_detalhe_corpo.add_child(_bloco_lista("Requisitos", "prancheta", requisitos, TemaCelularV4.OURO, "◆", "Requisitos"))
	if str(o.get("frase", "")) != "":
		alertas.append("“%s”" % str(o["frase"]))
	var bloco_alertas := _bloco_lista("Alertas", "aguardando", alertas, TemaCelularV4.LILAS, "!", "Alertas")
	_detalhe_corpo.add_child(bloco_alertas)
	if str(o.get("frase", "")) != "":
		bloco_alertas.find_children("Item", "Label", true, false)[-1].name = "FraseSatirica"
	var aviso := _rotulo(CatalogoLinkadao.texto("detalhe.aviso_ficcao", "Empresa fictícia."), 14, Color("#818595"), true)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detalhe_corpo.add_child(aviso)


func _bloco_lista(titulo_bloco: String, glifo: String, itens: Array, cor: Color, marcador: String, nome: String) -> PanelContainer:
	var caixa := _caixa_secao(cor)
	caixa.name = nome
	caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	caixa.add_child(col)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 6)
	cab.add_child(_glifo(glifo, 16))
	cab.add_child(_rotulo(titulo_bloco, 16, cor))
	col.add_child(cab)
	if itens.is_empty():
		col.add_child(_rotulo("Nada informado.", 14, Color("#818595"), true))
	for item in itens:
		# Marcador e texto separados: o texto do item fica idêntico ao dado real.
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 6)
		linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := _rotulo(marcador, 15, cor)
		m.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		linha.add_child(m)
		var l := _rotulo(str(item), 15, TemaCelularV4.CREME, true)
		l.name = "Item"
		linha.add_child(l)
		col.add_child(linha)
	return caixa


# ---------- Candidaturas: detalhe ----------

func abrir_candidatura(id: String) -> void:
	if _modo == "detalhe_candidatura" and _candidatura_aberta == id:
		return
	var c := ProcessoSeletivo.candidatura(Game.state, id)
	if c.is_empty():
		return
	_rolagem["candidaturas"] = _lista_rolagem.scroll_vertical
	_candidatura_aberta = id
	_modo = "detalhe_candidatura"
	_montar_corpo_candidatura(c)
	_aplicar_modo()
	_detalhe_rolagem.scroll_vertical = 0
	EstiloLinkadao.entrar(_detalhe_rolagem, Vector2(12, 0))
	primeiro_foco().grab_focus()


func candidatura_aberta() -> String:
	return _candidatura_aberta if _modo == "detalhe_candidatura" else ""


func fechar_detalhe_candidatura() -> void:
	if _modo != "detalhe_candidatura":
		return
	var id := _candidatura_aberta
	_candidatura_aberta = ""
	_modo = "candidaturas"
	_aplicar_modo()
	recarregar()
	_restaurar_rolagem(int(_rolagem["candidaturas"]))
	var card := card_candidatura(id)
	if card:
		card.grab_focus()


func _montar_corpo_candidatura(c: Dictionary) -> void:
	_limpar_corpo()
	var s := Game.state
	var etapa := str(c.get("etapa", ""))
	var g := StatusCandidaturaV4.grupo(etapa)
	var e := Linkadao.empresa_da_vaga({"empresa": c.get("empresa", "")})
	var topo := _caixa_secao(StatusCandidaturaV4.cor(g))
	topo.name = "Resumo"
	_detalhe_corpo.add_child(topo)
	var resumo := VBoxContainer.new()
	resumo.add_theme_constant_override("separation", 6)
	topo.add_child(resumo)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	resumo.add_child(linha)
	linha.add_child(_logo({"empresa_id": str(e.get("id_proposto", "")), "empresa": c.get("empresa", ""), "cor": ""}))
	linha.add_child(_separador())
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.add_theme_constant_override("separation", 1)
	linha.add_child(meio)
	meio.add_child(_rotulo(str(c.get("cargo", "")), 18, TemaCelularV4.CREME, true))
	meio.add_child(_rotulo(str(c.get("empresa", "")), 15, TemaCelularV4.AZUL, true))
	var chip := _chip(StatusCandidaturaV4.rotulo_etapa(etapa), StatusCandidaturaV4.cor(g), StatusCandidaturaV4.glifo(g) if g != "" else "prancheta", true)
	chip.name = "Status"
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(chip)
	var frase := StatusCandidaturaV4.frase(c)
	if frase != "":
		# A frase fica dentro do resumo, logo abaixo do status que ela comenta.
		var f := _rotulo(frase, 15, TemaCelularV4.CREME, true)
		f.name = "Frase"
		resumo.add_child(f)
	var historico := StatusCandidaturaV4.historico(s, c)
	var bloco := _bloco_lista("Andamento", "calendario", historico, TemaCelularV4.LILAS, "•", "Historico")
	_detalhe_corpo.add_child(bloco)
	# Lacuna declarada: o save não guarda um log de eventos, só o estado atual.
	# Notas finais com o mesmo recuo das caixas: salário guardado e a lacuna declarada.
	var notas := MarginContainer.new()
	notas.name = "Notas"
	for lado in ["left", "right"]:
		notas.add_theme_constant_override("margin_" + lado, 8)
	notas.add_theme_constant_override("margin_top", 2)
	_detalhe_corpo.add_child(notas)
	var col_notas := VBoxContainer.new()
	col_notas.add_theme_constant_override("separation", 4)
	notas.add_child(col_notas)
	# Anúncio "A combinar" só revela o valor na proposta (regra em Linkadao.salario_candidatura).
	var valor := Linkadao.salario_candidatura(s, c)
	var oculto := Linkadao.salario_oculto_na_candidatura(s, c)
	var texto_salario := ""
	if valor > 0:
		var modelo := "Salário, revelado só na proposta: %s/mês" if oculto else "Salário da vaga: %s/mês"
		texto_salario = modelo % Finance.formatar_curto(valor, s.moeda)
	elif oculto:
		texto_salario = "Salário da vaga: " + CatalogoLinkadao.texto("detalhe.salario_oculto", "A combinar")
	if texto_salario != "":
		var rot_salario := _rotulo(texto_salario, 15, TemaCelularV4.OURO, true)
		rot_salario.name = "SalarioCandidatura"
		col_notas.add_child(rot_salario)
	var lacuna := _rotulo("O jogo guarda só o estado atual da candidatura e as datas acima.", 14, Color("#818595"), true)
	lacuna.name = "Lacuna"
	col_notas.add_child(lacuna)


# ---------- Ações (recrutamento existente) ----------

func _ao_voltar() -> void:
	match _modo:
		"vagas":
			if celular:
				celular.fechar_painel()
		_:
			voltar()


func _ao_acao() -> void:
	match _modo:
		"vagas", "candidaturas":
			if celular:
				celular.fechar_painel()
		"detalhe_vaga":
			executar(str(_acao.get_meta("acao", "")), _vaga_aberta)
		"detalhe_candidatura":
			var acao := str(_acao.get_meta("acao", ""))
			if acao == "fechar":
				if celular:
					celular.fechar_painel()
				return
			var c := ProcessoSeletivo.candidatura(Game.state, _candidatura_aberta)
			executar(acao, str(c.get("vaga", "")))


func executar(acao: String, vaga_id: String) -> void:
	var s := Game.state
	match acao:
		"candidatar":
			pedir_candidatura(vaga_id)
		"teste":
			Game.teste_candidatura = ProcessoSeletivo.situacao(s, vaga_id)["id"]
			Transicao.ir_para(CENA_TESTE)
		"entrevista":
			Game.entrevista_candidatura = ProcessoSeletivo.situacao(s, vaga_id)["id"]
			Transicao.ir_para(CENA_ENTREVISTA)
		"proposta":
			if celular:
				celular.abrir_app("empregos")


## Confirmação antes de enviar. Cancelar não muda nada.
func pedir_candidatura(vaga_id: String) -> void:
	var v := Linkadao.vaga_aberta(Game.state, vaga_id)
	if v.is_empty():
		_popup("vaga_encerrada")
		return
	if celular == null:
		confirmar_candidatura(vaga_id)
		return
	celular.confirmar("Enviar candidatura?",
		"%s na %s. O RH responde no tempo dele." % [str(v.get("cargo", "")), str(v.get("empresa", ""))],
		confirmar_candidatura.bind(vaga_id), "Candidatar-se")


## Envia pela API existente, uma vez. Sem falso sucesso: o popup vem do resultado real.
func confirmar_candidatura(vaga_id: String) -> Dictionary:
	var r := Linkadao.candidatar(Game.state, vaga_id)
	if r["ok"]:
		Game.salvar()
	if _modo == "detalhe_vaga" and _vaga_aberta == vaga_id:
		_atualizar_rodape()
	recarregar()
	if celular:
		celular.atualizar_cabecalho()
	_popup(str(r["popup"]), int(r["dias"]))
	return r


func _popup(id: String, dias := 0) -> void:
	var p := CatalogoLinkadao.popup(id)
	if p.is_empty():
		return
	var mensagem := str(p.get("mensagem", ""))
	if mensagem.contains("%d"):
		mensagem = mensagem % dias
	if celular and celular.has_method("mostrar_popup"):
		celular.mostrar_popup(str(p.get("tipo", "informacao")), str(p.get("titulo", "")), mensagem)


func estado_rodape() -> Dictionary:
	return {"voltar": _voltar.text, "acao": _acao.text, "acao_desabilitada": _acao.disabled, "acao_id": str(_acao.get_meta("acao", ""))}


# ---------- Peças visuais ----------

func _rotulo(texto: String, tamanho: int, cor: Color, quebra := false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if quebra:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _textura_glifo(nome: String) -> Texture2D:
	var caminho := PASTA_GLIFOS + nome + ".png"
	return load(caminho) if ResourceLoader.exists(caminho) else null


## Glifo reduzido para controles que não limitam o ícone (LineEdit). Use metade exata do
## original para o pixel art continuar nítido.
func _glifo_reduzido(nome: String, lado: int) -> Texture2D:
	var original := _textura_glifo(nome)
	if original == null:
		return null
	var imagem := original.get_image()
	if imagem == null:
		return original
	imagem = imagem.duplicate()
	if imagem.is_compressed():
		imagem.decompress()
	imagem.resize(lado, lado, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(imagem)


func _glifo(nome: String, lado := 20) -> TextureRect:
	var t := TextureRect.new()
	t.name = "Glifo_" + nome
	t.texture = _textura_glifo(nome)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(lado, lado)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _logo(o: Dictionary) -> Control:
	var l := EstiloLinkadao.logo(str(o.get("empresa_id", "")), str(o.get("empresa", "")), str(o.get("cor", "")), 1)
	l.custom_minimum_size = Vector2(40, 40)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l


func _separador() -> ColorRect:
	var r := ColorRect.new()
	r.color = TemaCelularV4.CORAL
	r.custom_minimum_size = Vector2(2, 34)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Selo com texto (e glifo opcional). A cor nunca é o único sinal: o texto diz o estado.
func _chip(texto: String, cor: Color, glifo: String, cheio := false) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := cor if cheio else TemaCelularV4.FUNDO
	var sb := TemaCelularV4.caixa(fundo, cor, 1, 4)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	p.add_theme_stylebox_override("panel", sb)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 4)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(linha)
	if glifo != "":
		linha.add_child(_glifo(glifo, 14))
	var l := _rotulo(texto, 15, TemaCelularV4.FUNDO if cheio else cor)
	l.name = "Texto"
	linha.add_child(l)
	return p


func _caixa_secao(cor: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := TemaCelularV4.caixa(TemaCelularV4.FUNDO, cor, 2, 4)
	sb.set_content_margin_all(6)
	p.add_theme_stylebox_override("panel", sb)
	return p


## Fundo do campo de busca com margens que cabem em ALTURA_CONTROLE (o tema global usa
## margens maiores e faria o LineEdit crescer além da faixa da busca).
func _caixa_campo(borda: Color) -> StyleBoxFlat:
	var sb := TemaCelularV4.caixa(TemaCelularV4.FUNDO, borda, 1, 4)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb
