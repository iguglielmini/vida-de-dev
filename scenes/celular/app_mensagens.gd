extends AppCelular
## Caixa de entrada: abas Não lidas/Lidas à esquerda, mensagem aberta à direita.
## Mensagens com teste técnico ou entrevista têm o link e o botão de ação.
## Apagar pede um segundo toque para confirmar (apagar não desiste da vaga).

const CENA_TESTE := "res://scenes/teste/teste_tecnico.tscn"
const CENA_ENTREVISTA := "res://scenes/entrevista/entrevista.tscn"
const SEGUNDOS_PARA_CONFIRMAR := 3.0

var _lista: VBoxContainer
var _rolagem_lista: ScrollContainer
var _aba_nao_lidas: Button
var _aba_lidas: Button
var _mostrar_lidas := false
var _de: Label
var _assunto: Label
var _texto: Label
var _quando: Label
var _corpo_rolagem: ScrollContainer
var _rodape: HBoxContainer
var _link: LinkButton
var _area_link: Control
var _situacao: Label
var _acao: Button
var _remarcar: Button
var _recusar: Button
var _apagar: Button
var _confirmando := false
var _tween_apagar: Tween
var _aberta: Dictionary = {}
var _botoes: Array[Button] = []


func titulo() -> String:
	return "MENSAGENS"


func subtitulo() -> String:
	var n := ProcessoSeletivo.nao_lidas(Game.state)
	return "%d não lida%s" % [n, "" if n == 1 else "s"] if n > 0 else "Tudo lido"


func montar() -> void:
	var abas := HBoxContainer.new()
	abas.size = Vector2(200, 28)
	abas.add_theme_constant_override("separation", 4)
	add_child(abas)
	_aba_nao_lidas = _criar_aba(abas, false, 116)
	_aba_lidas = _criar_aba(abas, true, 80)
	var rolagem := ScrollContainer.new()
	_rolagem_lista = rolagem
	rolagem.position = Vector2(0, 34)
	rolagem.size = Vector2(200, ALTURA - 34)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rolagem)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 4)
	rolagem.add_child(_lista)

	var painel := PanelContainer.new()
	painel.theme_type_variation = "Dica"
	painel.position = Vector2(210, 0)
	painel.size = Vector2(LARGURA - 210, ALTURA)
	painel.clip_contents = true
	add_child(painel)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	painel.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 6)
	coluna.add_child(topo)
	_de = _rotulo(topo, 15, Paleta.AZUL_FOCO)
	_de.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_de.clip_text = true
	_apagar = Button.new()
	_apagar.add_theme_font_size_override("font_size", 15)
	_apagar.tooltip_text = "Apagar esta mensagem"
	_apagar.pressed.connect(_ao_apagar)
	topo.add_child(_apagar)
	# O corpo rola dentro do painel; os botões ficam sempre visíveis embaixo.
	_corpo_rolagem = ScrollContainer.new()
	_corpo_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_corpo_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(_corpo_rolagem)
	var corpo := VBoxContainer.new()
	corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.add_theme_constant_override("separation", 4)
	_corpo_rolagem.add_child(corpo)
	var largura_texto := LARGURA - 262
	_assunto = _rotulo(corpo, 19, Paleta.AMARELO)
	_assunto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_assunto.custom_minimum_size = Vector2(largura_texto, 0)
	_quando = _rotulo(corpo, 14, Paleta.CINZA_CLARO)
	_texto = _rotulo(corpo, 16, Paleta.PAPEL)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(largura_texto, 0)
	# O link do teste, como num e-mail de verdade.
	_link = LinkButton.new()
	_link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
	_link.add_theme_font_size_override("font_size", 17)
	_link.add_theme_color_override("font_color", Paleta.AZUL_FOCO)
	_link.add_theme_color_override("font_hover_color", Paleta.AMARELO)
	_link.add_theme_color_override("font_focus_color", Paleta.AMARELO)
	_link.add_theme_color_override("font_disabled_color", Paleta.TEXTO_DESATIVADO)
	_link.pressed.connect(_executar_acao)
	# LinkButton não tem clip_text; limita o endereço sem alargar o painel.
	_area_link = Control.new()
	_area_link.custom_minimum_size = Vector2(largura_texto, 22)
	_area_link.clip_contents = true
	corpo.add_child(_area_link)
	_area_link.add_child(_link)
	_situacao = _rotulo(corpo, 15, Paleta.CINZA_CLARO)
	_situacao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_situacao.custom_minimum_size = Vector2(largura_texto, 0)
	var rodape := HBoxContainer.new()
	_rodape = rodape
	rodape.alignment = BoxContainer.ALIGNMENT_END
	rodape.add_theme_constant_override("separation", 8)
	coluna.add_child(rodape)
	_remarcar = Button.new()
	_remarcar.text = "Remarcar"
	_remarcar.tooltip_text = "Só dá para remarcar uma vez, e o RH anota"
	_remarcar.pressed.connect(_ao_remarcar)
	rodape.add_child(_remarcar)
	_recusar = Button.new()
	_recusar.text = "Recusar"
	_recusar.pressed.connect(_responder_proposta.bind(false))
	rodape.add_child(_recusar)
	_acao = Button.new()
	_acao.theme_type_variation = "Primario"
	_acao.size_flags_vertical = Control.SIZE_SHRINK_END
	_acao.pressed.connect(_executar_acao)
	rodape.add_child(_acao)

	_montar_lista()
	_mostrar_vazio()
	Game.tempo_mudou.connect(_atualizar_acao)


func _criar_aba(pai: Control, lidas: bool, largura: float) -> Button:
	var botao := Button.new()
	botao.custom_minimum_size = Vector2(largura, 28)
	botao.add_theme_font_size_override("font_size", 15)
	botao.clip_text = true
	botao.toggle_mode = true
	botao.pressed.connect(_trocar_aba.bind(lidas))
	pai.add_child(botao)
	return botao


func _trocar_aba(lidas: bool) -> void:
	_mostrar_lidas = lidas
	_rolagem_lista.scroll_vertical = 0
	_montar_lista()
	_mostrar_vazio()


func _mostrar_vazio() -> void:
	_cancelar_apagar()
	_aberta = {}
	_de.text = ""
	_quando.text = ""
	_corpo_rolagem.scroll_vertical = 0
	_rodape.hide()
	_link.hide()
	_area_link.hide()
	_situacao.text = ""
	_situacao.hide()
	_acao.hide()
	_remarcar.hide()
	_recusar.hide()
	_apagar.hide()
	if Game.state.mensagens.is_empty():
		_assunto.text = "Nenhuma mensagem"
		_texto.text = "Candidate-se em Vagas. Cada RH responde no seu tempo, e alguns nunca respondem."
	elif _botoes.is_empty():
		_assunto.text = "Nenhuma mensagem lida" if _mostrar_lidas else "Tudo em dia!"
		_texto.text = "As mensagens que você abrir ficam nesta aba." if _mostrar_lidas else "Nenhuma mensagem não lida. Seu histórico está na aba Lidas."
	else:
		_assunto.text = "Escolha uma mensagem"
		_texto.text = "Toque em um assunto à esquerda para ler. Ao abrir, a mensagem vai para Lidas."


func primeiro_foco() -> Control:
	return _botoes[0] if not _botoes.is_empty() else _aba_nao_lidas


func _montar_lista() -> void:
	for filho in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	_botoes.clear()
	var mensagens := Game.state.mensagens
	var nao_lidas := ProcessoSeletivo.nao_lidas(Game.state)
	_aba_nao_lidas.text = "Não lidas (%d)" % nao_lidas
	_aba_lidas.text = "Lidas (%d)" % (mensagens.size() - nao_lidas)
	_aba_nao_lidas.tooltip_text = _aba_nao_lidas.text
	_aba_lidas.tooltip_text = _aba_lidas.text
	_aba_nao_lidas.set_pressed_no_signal(not _mostrar_lidas)
	_aba_lidas.set_pressed_no_signal(_mostrar_lidas)
	_aba_nao_lidas.theme_type_variation = "" if _mostrar_lidas else "Primario"
	_aba_lidas.theme_type_variation = "Primario" if _mostrar_lidas else ""
	for i in range(mensagens.size() - 1, -1, -1): # mais nova primeiro
		var m: Dictionary = mensagens[i]
		if bool(m.get("lida", false)) != _mostrar_lidas:
			continue
		var b := Button.new()
		b.text = ("● " if not m["lida"] else "") + str(m["assunto"]) + _marca_da_lista(m)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.tooltip_text = "%s: %s" % [m["de"], m["assunto"]]
		b.custom_minimum_size = Vector2(0, 32)
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(_abrir.bind(m))
		_lista.add_child(b)
		_botoes.append(b)
	if _botoes.is_empty():
		var vazio := _rotulo(_lista, 16, Paleta.CINZA_CLARO)
		vazio.text = "Nenhuma mensagem lida." if _mostrar_lidas else "Nenhuma mensagem não lida."
		vazio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vazio.size_flags_horizontal = Control.SIZE_EXPAND_FILL


## Chegar mensagem nova atualiza as abas sem tirar o jogador da leitura atual.
func atualizar_mensagens() -> void:
	_montar_lista()
	if _aberta.is_empty():
		_mostrar_vazio()
	else:
		_mostrar_acao(_aberta)
	celular.atualizar_cabecalho()


func _abrir(m: Dictionary) -> void:
	_aberta = m
	_cancelar_apagar()
	_apagar.show()
	var nova: bool = not m["lida"]
	m["lida"] = true
	_de.text = str(m["de"])
	_de.tooltip_text = _de.text
	_quando.text = "%s, %s às %s" % [GameClock.nome_dia(int(m["dia"])), GameClock.formatar_data(int(m["dia"])), GameClock.formatar_hora(int(m["minuto"]))]
	_corpo_rolagem.scroll_vertical = 0
	_assunto.text = m["assunto"]
	_texto.text = m["texto"]
	_mostrar_acao(m)
	if nova:
		Game.salvar()
		_montar_lista()
		celular.atualizar_cabecalho()
		# O botão da mensagem saiu da aba Não lidas; mantém a navegação por teclado.
		primeiro_foco().grab_focus()


func abrir_proposta(id: String) -> void:
	_trocar_aba(true)
	for m in Game.state.mensagens:
		var acao: Dictionary = m.get("acao", {})
		if acao.get("tipo", "") == "proposta" and acao.get("candidatura", "") == id:
			_abrir(m)
			return
	var c := ProcessoSeletivo.candidatura(Game.state, id)
	if c.is_empty():
		return
	_abrir({"de": "RH · " + str(c["empresa"]), "assunto": "Proposta: " + str(c["cargo"]),
		"texto": "Confira as condições antes de assinar.", "dia": Game.state.dia, "minuto": Game.state.minuto, "lida": true,
		"acao": {"tipo": "proposta", "candidatura": id}})
	_apagar.hide()


## Link e situação: teste (prazo, expirado, feito) ou entrevista (horário, chamada aberta, perdida).
func _mostrar_acao(m: Dictionary) -> void:
	var acao: Dictionary = m.get("acao", {})
	_link.visible = false
	_acao.visible = false
	_remarcar.visible = false
	_recusar.visible = false
	_situacao.text = ""
	match acao.get("tipo", ""):
		"teste":
			_mostrar_teste(ProcessoSeletivo.candidatura(Game.state, acao["candidatura"]))
		"entrevista":
			_mostrar_entrevista(ProcessoSeletivo.candidatura(Game.state, acao["candidatura"]))
		"proposta":
			_mostrar_proposta(ProcessoSeletivo.candidatura(Game.state, acao["candidatura"]))
	_rodape.visible = _acao.visible or _remarcar.visible or _recusar.visible
	_area_link.visible = _link.visible
	_situacao.visible = _situacao.text != ""


func _atualizar_acao(_s: GameState) -> void:
	if not _aberta.is_empty() and not is_queued_for_deletion():
		_mostrar_acao(_aberta)


func _mostrar_proposta(c: Dictionary) -> void:
	var p: Dictionary = c.get("proposta", {})
	if p.is_empty():
		_situacao_com_cor("Proposta indisponível.", Paleta.CINZA_CLARO)
		return
	_texto.text = "%s/mês · %s\n%s\nInício: %s, %s.\nPagamento: %s." % [
		Finance.formatar_moeda(int(p.get("salario", 0)), Game.state.moeda), p.get("contrato", ""), p.get("escala", ""),
		GameClock.nome_dia(int(p.get("inicio_dia", 1))), GameClock.formatar_data(int(p.get("inicio_dia", 1))), _regra_pagamento(p)]
	_texto.text += "\n\n" + str(_aberta.get("texto", ""))
	if Contratacao.pode_responder(Game.state, c):
		_situacao_com_cor("Responda até %s." % ProcessoSeletivo.formatar_momento(int(p.get("prazo", 0))), Paleta.AMARELO)
		if not Game.state.emprego.is_empty():
			_texto.text = "Ao aceitar, você sai da %s e assume este contrato. Os demais processos continuam abertos.\n\n" % Game.state.emprego.get("empresa", "empresa atual") + _texto.text
		_acao.text = "Aceitar" if Game.state.emprego.is_empty() else "Aceitar troca"
		_acao.visible = true
		_recusar.visible = true
	else:
		var situacoes := {"contratada": "Aceita! Confira o app Empregos.", "encerrada": "Contrato anterior encerrado.",
			"proposta_recusada": "Você recusou esta proposta.", "proposta_expirada": "O prazo da proposta acabou."}
		_situacao_com_cor(situacoes.get(c.get("etapa", ""), "O prazo da proposta acabou."), Paleta.CINZA_CLARO)


func _regra_pagamento(p: Dictionary) -> String:
	match p.get("pagamento", "dia_10"):
		"clt":
			return "40% no dia 15; saldo no dia 30 (último dia em fevereiro)"
		"quinto_util":
			return "5º dia útil do mês seguinte"
	return "dia 10 do mês seguinte"


func _mostrar_teste(c: Dictionary) -> void:
	_link.visible = true
	_link.text = "testes.contrataja.dev/" + _slug(c)
	match c.get("etapa", ""):
		"teste":
			var falta := int(c["prazo"]) - ProcessoSeletivo.agora(Game.state)
			var horas := int(falta / 60.0)
			_situacao_com_cor("Prazo: %s. Faltam %dh%02d." % [ProcessoSeletivo.formatar_momento(int(c["prazo"])), horas, falta % 60],
				Paleta.AMARELO if horas >= 6 else Paleta.ROSA)
			_link.disabled = false
			_acao.text = "Fazer o teste ▶"
			_acao.visible = true
		"expirada":
			_link.disabled = true
			_situacao_com_cor("Link expirado. Dá para se candidatar de novo em %d dias." % ProcessoSeletivo.dias_para_refazer(Game.state, c["vaga"]), Paleta.ROSA)
		_:
			_link.disabled = true
			_situacao_com_cor("Teste já feito: %d acertos." % int(c.get("acertos", 0)), Paleta.CINZA_CLARO)


func _mostrar_entrevista(c: Dictionary) -> void:
	_link.visible = true
	_link.text = "meet.contrataja.dev/" + _slug(c) + "-entrevista"
	if c.get("etapa", "") != "entrevista":
		_link.disabled = true
		var texto := "Entrevista já aconteceu."
		match c.get("etapa", ""):
			"faltou":
				texto = "Você perdeu a entrevista. Dá para tentar de novo em %d dias." % ProcessoSeletivo.dias_para_refazer(Game.state, c["vaga"])
			"proposta":
				texto = "Entrevista feita. Veja a proposta nas mensagens!"
		_situacao_com_cor(texto, Paleta.CINZA_CLARO)
		return
	var quando := ProcessoSeletivo.formatar_momento(int(c["entrevista_em"]))
	match ProcessoSeletivo.janela_entrevista(Game.state, c):
		"aberta":
			_link.disabled = false
			_situacao_com_cor("A chamada está aberta! Marcada para %s." % quando, Paleta.VERDE)
			_acao.text = "Entrar na chamada ▶"
			_acao.visible = true
		"cedo":
			_link.disabled = true
			_situacao_com_cor("Marcada para %s. O link abre 15 minutos antes." % quando, Paleta.AMARELO)
			_remarcar.visible = not c.get("remarcada", false)
		_:
			_link.disabled = true
			_situacao_com_cor("A chamada já fechou.", Paleta.ROSA)


func _situacao_com_cor(texto: String, cor: Color) -> void:
	_situacao.text = texto
	_situacao.add_theme_color_override("font_color", cor)


## "Banco Itaquá" → "banco-itaqua", como num endereço de verdade.
func _slug(c: Dictionary) -> String:
	var texto := str(c.get("empresa", "")).to_lower().replace(" ", "-")
	for de_para in [["á", "a"], ["à", "a"], ["â", "a"], ["ã", "a"], ["é", "e"], ["ê", "e"], ["í", "i"], ["ó", "o"], ["ô", "o"], ["õ", "o"], ["ú", "u"], ["ç", "c"]]:
		texto = texto.replace(de_para[0], de_para[1])
	return texto


## Na lista, mensagens com ação mostram a situação depois do assunto.
func _marca_da_lista(m: Dictionary) -> String:
	var acao: Dictionary = m.get("acao", {})
	var tipo: String = acao.get("tipo", "")
	if tipo == "":
		return ""
	var c := ProcessoSeletivo.candidatura(Game.state, acao["candidatura"])
	match [tipo, c.get("etapa", "")]:
		["proposta", "proposta"]:
			return " · responder"
		["proposta", "proposta_recusada"]:
			return " · recusada"
		["proposta", "proposta_expirada"]:
			return " · expirou"
		["teste", "teste"]:
			return " · aberto"
		["teste", "expirada"]:
			return " · expirou"
		["entrevista", "entrevista"]:
			return " · marcada"
		["entrevista", "faltou"]:
			return " · perdida"
	return " · feito"


func _executar_acao() -> void:
	var acao: Dictionary = _aberta.get("acao", {})
	if not _acao.visible:
		return
	match acao.get("tipo", ""):
		"proposta":
			_responder_proposta(true)
		"teste":
			Game.teste_candidatura = acao["candidatura"]
			Transicao.ir_para(CENA_TESTE)
		"entrevista":
			Game.entrevista_candidatura = acao["candidatura"]
			Transicao.ir_para(CENA_ENTREVISTA)


func _responder_proposta(aceitar: bool) -> void:
	if aceitar and not Trabalho.pode_dormir(Game.state):
		celular.avisar("Volte para casa antes de trocar de emprego. A proposta continua disponível até o prazo.")
		return
	var acao: Dictionary = _aberta.get("acao", {})
	if not Game.responder_proposta(str(acao.get("candidatura", "")), aceitar):
		_mostrar_acao(_aberta)
		celular.avisar("Esta proposta não está mais disponível.")
		return
	if aceitar:
		celular.abrir_app("empregos")
		celular.avisar("Contrato fechado! O boleto agradece.")
	else:
		celular.avisar("Proposta recusada. A busca continua.")


func _ao_remarcar() -> void:
	var acao: Dictionary = _aberta.get("acao", {})
	if ProcessoSeletivo.remarcar_entrevista(Game.state, acao.get("candidatura", "")).is_empty():
		return
	Game.salvar()
	celular.avisar("Entrevista remarcada. O RH anotou.")
	_trocar_aba(true)
	_abrir(Game.state.mensagens[-1]) # confirmação solicitada, com o horário novo
	celular.atualizar_cabecalho()


## Primeiro toque arma, segundo apaga. Se não confirmar em 3 segundos, desarma.
func _ao_apagar() -> void:
	if _aberta.is_empty():
		return
	if not _confirmando:
		_confirmando = true
		_apagar.text = "Apagar mesmo?"
		_apagar.theme_type_variation = "Primario"
		_tween_apagar = create_tween()
		_tween_apagar.tween_interval(SEGUNDOS_PARA_CONFIRMAR)
		_tween_apagar.tween_callback(_cancelar_apagar)
		return
	ProcessoSeletivo.excluir_mensagem(Game.state, _aberta["id"])
	Game.salvar()
	_cancelar_apagar()
	_montar_lista()
	_mostrar_vazio()
	celular.atualizar_cabecalho()
	celular.avisar("Mensagem apagada.")
	if not _botoes.is_empty():
		_botoes[0].grab_focus()


func _cancelar_apagar() -> void:
	_confirmando = false
	if _tween_apagar:
		_tween_apagar.kill()
	_apagar.text = "Apagar"
	_apagar.theme_type_variation = ""


func _rotulo(pai: Control, tamanho: int, cor: Color) -> Label:
	var r := Label.new()
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	pai.add_child(r)
	return r
