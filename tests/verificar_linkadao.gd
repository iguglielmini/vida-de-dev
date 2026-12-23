extends SceneTree
## Celular V4 e Linkadão V4 integrados no jogo. Não escreve no save do jogador.
## godot --headless -s tests/verificar_linkadao.gd
## Com janela: godot -s tests/verificar_linkadao.gd -- --capturas
## Capturas em _arquivo_local/relatorios_validacao/celular_v4/ (fora do Git).
## Não cite as classes Celular, Moradores, StatusCandidaturaV4 ou TemaCelularV4 pelo nome:
## com -s o script compila antes dos autoloads. Tudo é carregado em tempo de execução.
## A versão V1 deste verificador ficou em referencia/linkadao/v1_rollback/.

const PASTA := "res://_arquivo_local/relatorios_validacao/celular_v4/"
const TELEFONE := Rect2(624, 18, 190, 354)
const PAINEL := Rect2(20, 18, 584, 354)
const LISTA := TemaCelularV4.PAINEL_LISTA
const RODAPE := TemaCelularV4.PAINEL_RODAPE

var _falhas: Array[String] = []
var _game: Node
var _settings: Node
var _celular: Control
var _status_v4


func _init() -> void:
	_rodar.call_deferred()


func _verificar(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
		printerr("FALHA: " + mensagem)


func _acomodar(n := 6) -> void:
	for i in n:
		await process_frame


func _capturar(nome: String) -> void:
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await create_timer(0.45).timeout
		await RenderingServer.frame_post_draw
		var pasta := ProjectSettings.globalize_path(PASTA)
		DirAccess.make_dir_recursive_absolute(pasta)
		root.get_texture().get_image().save_png(pasta + nome + ".png")


func _app() -> Control:
	return _celular.app()


func _palco_rect(no: Control) -> Rect2:
	var palco: Control = _celular.get_node("Camada/Overlay/Palco")
	return Rect2(no.global_position - palco.global_position, no.size)


func _dentro_painel(no: Control, mensagem: String) -> void:
	var r := _palco_rect(no)
	_verificar(PAINEL.grow(1).encloses(r), "%s (%s em %s)" % [mensagem, str(r), str(PAINEL)])


## Com janela, transições levam ~0,2 s; sem janela são instantâneas.
func _assentar() -> void:
	await _acomodar(2)
	if DisplayServer.get_name() != "headless":
		await create_timer(0.35).timeout


func _tecla(acao: String) -> void:
	var e := InputEventAction.new()
	e.action = acao
	e.pressed = true
	Input.parse_input_event(e)
	await _acomodar(2)
	var solta := InputEventAction.new()
	solta.action = acao
	solta.pressed = false
	Input.parse_input_event(solta)
	await _acomodar(2)


func _abrir_celular() -> void:
	_celular = load("res://scenes/celular/celular.tscn").instantiate()
	root.add_child(_celular)
	await _acomodar()


func _botao_home(rotulo: String) -> Button:
	for b in _celular.home().botoes():
		if str(b.get_meta("rotulo")) == rotulo:
			return b
	return null


func _rodar() -> void:
	create_timer(90.0).timeout.connect(func():
		printerr("Verificação do celular V4 excedeu 90 segundos.")
		quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	_verificar(memoria.reload() == OK, "stub de save carrega")
	root.get_node("SaveSystem").set_script(memoria)
	_game = root.get_node("Game")
	_settings = root.get_node("Settings")
	_status_v4 = load("res://ui/celular_v4/status_candidatura_v4.gd")
	_game.state = Simulation.nova_partida({"semente": 42, "regiao_grupo": "brasil", "regiao_lugar": "Paraíba"})
	_game.state.nome = "Ítalo"
	_game.rodando = false
	_settings.reduzir_movimento = false
	root.size = Vector2i(844, 390)

	# ---------- Casca: telefone retrato fixo e painel só depois da escolha ----------
	await _abrir_celular()
	var telefone: Rect2 = _celular.rect_telefone()
	_verificar(telefone == TELEFONE, "telefone retrato fixo em (624,18,190,354): %s" % str(telefone))
	_verificar(not _celular.painel_aberto(), "home abre só com o telefone")
	_verificar(_celular.app_atual() == "inicio", "sem app no painel")
	var home: Control = _celular.home()
	_verificar(home.botoes().size() == 9, "página 1 com 3×3")
	var rotas := {"Linkadão": "vagas", "Contratos": "empregos", "Banco": "banco", "Mensagens": "mensagens", "Agenda": "agenda", "Saúde": "saude", "Expediente": "trabalho", "Garagem": "transporte"}
	for rotulo in rotas:
		var b := _botao_home(rotulo)
		_verificar(b != null and str(b.get_meta("app_id")) == rotas[rotulo] and str(b.get_meta("estado")) == "ativo", "rota real " + rotulo)
	_verificar(str(_botao_home("Imóveis").get_meta("estado")) == "bloqueado", "Imóveis bloqueado")
	for b in home.botoes():
		var nome: Label = b.get_node("Nome")
		var fonte: Font = nome.get_theme_font("font")
		var largura := fonte.get_string_size(nome.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nome.get_theme_font_size("font_size")).x
		var inicio := nome.position.x
		var centro := inicio + largura / 2.0
		var celula: float = b.size.x
		_verificar(inicio >= 0.0 and inicio + largura <= celula and absf(centro - celula / 2.0) <= 1.0, "nome %s centralizado e dentro da célula (início %.1f, texto %.0f px)" % [nome.text, inicio, largura])
	await _capturar("01-home-pagina-1")
	home.mostrar_pagina(1)
	await _acomodar()
	_verificar(home.pagina() == 1 and home.botoes().size() == 5, "página 2 com os demais ícones")
	var estudos := _botao_home("Estudos")
	_verificar(estudos != null and str(estudos.get_meta("app_id")) == "" and str(estudos.get_meta("estado")) == "planejado", "Estudos sem rota inventada")
	var evolucao := _botao_home("Evolução")
	_verificar(evolucao != null and str(evolucao.get_meta("app_id")) == "evolucao" and str(evolucao.get_meta("estado")) == "ativo", "Evolução abre o app real")
	await _capturar("02-home-pagina-2")
	_botao_home("Casa").pressed.emit()
	await _acomodar()
	_verificar(not _celular.painel_aberto(), "ícone bloqueado não abre painel")
	home.mostrar_pagina(0)
	await _acomodar()
	# Teclado: setas andam o foco pela grade; os botões ‹ › trocam a página.
	var b0: Button = home.botoes()[0]
	b0.grab_focus()
	await _acomodar()
	await _tecla("ui_right")
	_verificar(root.gui_get_focus_owner() == home.botoes()[1], "seta direita anda o foco na grade")
	home.get_node("Paginacao/Proxima").pressed.emit()
	await _acomodar()
	_verificar(home.pagina() == 1, "botão › vai para a página 2")
	home.get_node("Paginacao/Anterior").pressed.emit()
	await _acomodar()
	_verificar(home.pagina() == 0, "botão ‹ volta à página 1")

	_botao_home("Linkadão").pressed.emit()
	await _assentar()
	_verificar(_celular.painel_aberto() and _celular.app_atual() == "vagas", "Linkadão abre no painel")
	_verificar(_celular.rect_telefone() == TELEFONE, "telefone não mexe ao abrir o painel")
	_verificar(_celular.rect_painel() == PAINEL, "painel em (20,18,584,354): %s" % str(_celular.rect_painel()))
	_verificar(home.selecionado() == "vagas", "ícone do app aberto em ouro")
	var app := _app()
	_verificar(app.has_method("painel_cheio") and app.painel_cheio(), "Linkadão usa o painel inteiro")

	# ---------- Vagas ----------
	_verificar(app.modo() == "vagas", "abre na aba Vagas")
	_verificar(app.cartoes().size() == _game.state.vagas.size(), "um card por vaga real")
	var lista: ScrollContainer = app.lista_rolagem()
	_verificar(_palco_rect(lista) == Rect2(PAINEL.position + LISTA.position, LISTA.size), "lista na área do manifesto")
	_verificar(lista.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED, "sem scroll horizontal")
	var novas := GeradorVagas.novas_hoje(_game.state)
	_verificar(app.get("_contador").text.contains(str(novas)) or novas == 0, "contador de vagas novas real")
	for c in app.cartoes():
		_verificar(c.size.y >= 58 and c.size.x <= LISTA.size.x, "card de vaga com altura mínima e sem estourar")
		var rotulos: Array = c.find_children("*", "Label", true, false)
		_verificar(c.find_child("VerVaga", true, false) is Button, "CTA Ver vaga no card é um botão")
		for r in rotulos:
			_verificar(not str(r.text).contains("concorrência") and not str(r.text).contains("%"), "sem badge inventado")
	var cab := _palco_rect(app.get_node("Cabecalho"))
	var rod := _palco_rect(app.get_node("Rodape"))
	await _capturar("03-linkadao-vagas")
	lista.scroll_vertical = 10000
	await _acomodar()
	_verificar(_palco_rect(app.get_node("Cabecalho")) == cab and _palco_rect(app.get_node("Rodape")) == rod, "cabeçalho e rodapé fixos com scroll")
	await _capturar("04-linkadao-vagas-scroll")
	lista.scroll_vertical = 0
	# Teclado: foco no primeiro card, seta desce, Enter abre, Esc volta e restaura foco.
	var primeiro: Control = app.primeiro_foco()
	primeiro.grab_focus()
	await _acomodar()
	var segundo := primeiro.find_valid_focus_neighbor(SIDE_BOTTOM)
	await _tecla("ui_down")
	_verificar(root.gui_get_focus_owner() == segundo, "seta para baixo anda pelos cards")
	var id_vaga: String = str(segundo.get_meta("vaga_id", ""))
	await _tecla("ui_accept")
	_verificar(app.modo() == "detalhe_vaga" and app.vaga_aberta() == id_vaga, "Enter abre o detalhe")
	_verificar(_celular.rect_telefone() == TELEFONE and _celular.rect_painel() == PAINEL, "detalhe no mesmo painel, telefone parado")
	await _tecla("ui_cancel")
	_verificar(app.modo() == "vagas" and _celular.painel_aberto(), "Esc volta à lista sem fechar o painel")
	_verificar(root.gui_get_focus_owner() == app.cartao(id_vaga), "foco volta ao card aberto")

	# ---------- Detalhe da vaga ----------
	var vaga_br: Dictionary = _game.state.vagas[0]
	app.abrir_detalhe(vaga_br["id"])
	await _assentar()
	var det: ScrollContainer = app.detalhe_rolagem()
	_verificar(_palco_rect(det) == Rect2(PAINEL.position + TemaCelularV4.PAINEL_DETALHE.position, TemaCelularV4.PAINEL_DETALHE.size), "detalhe na área rolável do manifesto (obtido %s, mínimo do corpo %s)" % [_palco_rect(det), det.get_child(0).get_combined_minimum_size() if det.get_child_count() > 0 else Vector2.ZERO])
	# Abrir, voltar e abrir de novo no meio da animação não deixa o detalhe deslocado.
	app.fechar_detalhe()
	app.abrir_detalhe(vaga_br["id"])
	app.fechar_detalhe()
	app.abrir_detalhe(vaga_br["id"])
	await _acomodar(2)
	await create_timer(0.4).timeout
	_verificar(_palco_rect(det) == Rect2(PAINEL.position + TemaCelularV4.PAINEL_DETALHE.position, TemaCelularV4.PAINEL_DETALHE.size), "reabrir rápido não acumula deslocamento (obtido %s)" % _palco_rect(det))
	var textos: Array = det.find_children("*", "Label", true, false).map(func(r): return str(r.text))
	var empresa := CatalogoLinkadao.empresa(str(vaga_br.get("empresa_id", "")))
	if not empresa.is_empty():
		for item in empresa["vantagens"]:
			_verificar(textos.any(func(t): return t.contains(item)), "positivo real: " + item)
		for item in empresa["onus"]:
			_verificar(textos.any(func(t): return t.contains(item)), "negativo real: " + item)
	_verificar(textos.any(func(t): return t.contains("Na prática")), "frase satírica da vaga no detalhe")
	_verificar(app.estado_rodape()["voltar"] == "Voltar às vagas" and app.estado_rodape()["acao"].begins_with("Candidatar-se"), "rodapé do detalhe")
	await _capturar("05-detalhe-vaga")

	# Candidatar: confirmação; Cancelar não muda nada.
	var antes: int = _game.state.candidaturas.size()
	app.get("_acao").pressed.emit()
	await _acomodar()
	_verificar(_celular.confirmacao_aberta(), "confirmação antes de enviar")
	var modal: Control = _celular.confirmacao()
	_verificar(modal.z_index > 50, "confirmação acima do painel e do telefone")
	await _capturar("06-confirmacao")
	modal.find_child("Cancelar", true, false).pressed.emit()
	await _acomodar()
	_verificar(not _celular.confirmacao_aberta() and _game.state.candidaturas.size() == antes, "Cancelar não cria candidatura")
	# Esc fecha só a confirmação.
	app.get("_acao").pressed.emit()
	await _acomodar()
	await _tecla("ui_cancel")
	_verificar(not _celular.confirmacao_aberta() and app.modo() == "detalhe_vaga" and _game.state.candidaturas.size() == antes, "Esc fecha só o modal")
	# Confirmar envia uma única vez.
	app.get("_acao").pressed.emit()
	await _acomodar()
	_celular.confirmacao().find_child("Confirmar", true, false).pressed.emit()
	await _acomodar()
	_verificar(_game.state.candidaturas.size() == antes + 1, "uma candidatura pela API existente")
	var popup: PopupNotificacao = _celular.popup()
	_verificar(popup != null and popup.aberto() and popup.titulo_atual() == "Candidatura enviada", "popup de sucesso real")
	_verificar(app.estado_rodape()["acao_desabilitada"], "detalhe marca a vaga já candidatada")
	await _capturar("07-candidatura-enviada")
	popup.fechar()
	await _acomodar()
	app.confirmar_candidatura(vaga_br["id"])
	await _acomodar()
	_verificar(_game.state.candidaturas.size() == antes + 1, "duplicada bloqueada")
	_verificar(popup.aberto() and popup.titulo_atual() == "Candidatura já realizada", "aviso de duplicidade, sem falso sucesso")
	await _capturar("08-popup-duplicada")
	popup.fechar()
	await _acomodar()
	app.fechar_detalhe()
	await _acomodar()

	# Filtros e restauração de rolagem.
	app.abrir_filtros()
	await _acomodar()
	var painel_f: Control = app.painel_filtros()
	_verificar(painel_f != null, "filtros abrem")
	if painel_f:
		_dentro_painel(painel_f, "filtros dentro do painel")
		await _capturar("09-filtros")
		await _tecla("ui_cancel")
		_verificar(app.painel_filtros() == null and _celular.painel_aberto(), "Esc fecha só os filtros")
	app.aplicar_filtros({"nivel": "senior", "stack": "nao_existe"})
	await _acomodar()
	_verificar(app.cartoes().is_empty() and app.vazio_visivel(), "estado vazio com filtro")
	if popup.aberto():
		popup.fechar()
	app.limpar_filtros()
	await _acomodar()
	_verificar(app.cartoes().size() == _game.state.vagas.size(), "limpar volta a lista")
	app.buscar("nada que exista")
	await _acomodar()
	_verificar(app.cartoes().is_empty(), "busca sem resultado")
	app.buscar("")
	await _acomodar()

	# Textos longos: card cresce em altura, sem estourar a largura nem cortar.
	_game.state.vagas[1]["empresa"] = "Consultoria de Sistemas Corporativos e Reuniões Intermináveis LTDA"
	_game.state.vagas[1]["cargo"] = "Unicórnio Engenheiro de Plataforma Full Stack Sênior Especialista Generalista"
	_game.state.vagas[1]["descricao"] = [("Frase muito longa ").repeat(30)]
	app.recarregar()
	await _acomodar(10)
	var longo: Control = app.cartao(_game.state.vagas[1]["id"])
	_verificar(longo.size.x <= LISTA.size.x and longo.size.y > 58, "nome extenso quebra linha e cresce em altura")
	app.abrir_detalhe(_game.state.vagas[1]["id"])
	await _acomodar(10)
	await _assentar()
	_verificar(app.detalhe_rolagem().get_v_scroll_bar().max_value > app.detalhe_rolagem().size.y, "descrição extensa rola no detalhe")
	_verificar(_palco_rect(app.get_node("Rodape")) == rod, "rodapé imóvel com texto longo")
	app.fechar_detalhe()
	await _acomodar()
	lista.scroll_vertical = 120
	await _acomodar()
	var rolagem_antes := lista.scroll_vertical
	app.abrir_detalhe(_game.state.vagas[2]["id"])
	await _acomodar()
	app.fechar_detalhe()
	await _acomodar(4)
	_verificar(absi(lista.scroll_vertical - rolagem_antes) <= 2, "voltar do detalhe restaura a rolagem")

	# Feed vazio.
	var cheias: Array[Dictionary] = _game.state.vagas.duplicate()
	_game.state.vagas.clear()
	app.recarregar()
	await _acomodar()
	_verificar(app.texto_vazio() == CatalogoLinkadao.texto("vazio.feed"), "feed vazio")
	_game.state.vagas = cheias
	app.recarregar()
	await _acomodar()

	# ---------- Candidaturas ----------
	# Estados reais montados pela regra: enviada, teste, reprovada, proposta, contratada, sem resposta e expirada.
	var s: GameState = _game.state
	var ids: Array = []
	for i in range(1, mini(7, s.vagas.size())):
		var v: Dictionary = s.vagas[i]
		if ProcessoSeletivo.pode_candidatar(s, v["id"]):
			ProcessoSeletivo.candidatar(s, v, RandomNumberGenerator.new())
			ids.append(s.candidaturas[-1]["id"])
	var etapas := ["teste", "reprovada", "proposta", "contratada", "sem_resposta", "expirada"]
	for i in mini(ids.size(), etapas.size()):
		var c := ProcessoSeletivo.candidatura(s, ids[i])
		c["etapa"] = etapas[i]
		c["dia_resultado"] = s.dia
		if etapas[i] == "teste":
			c["prazo"] = (s.dia + 2) * ProcessoSeletivo.MINUTOS_POR_DIA
	app.trocar_aba("candidaturas")
	await _acomodar(8)
	_verificar(app.modo() == "candidaturas", "aba Candidaturas")
	_verificar(app.get("_contador").text.contains("%d candidatura" % s.candidaturas.size()), "contador real de candidaturas")
	_verificar(app.cards_candidatura().size() == s.candidaturas.size(), "um card por candidatura")
	for c in s.candidaturas:
		var card: Control = app.card_candidatura(c["id"])
		_verificar(card != null and card.size.y >= 58, "card de candidatura com altura mínima")
		if card == null:
			continue
		var chip: Control = card.find_child("Status", true, false)
		var g: String = _status_v4.grupo(str(c["etapa"]))
		_verificar(str(chip.get_meta("grupo")) == g, "grupo visual de %s" % c["etapa"])
		var texto_chip: String = chip.find_child("Texto", true, false).text
		_verificar(texto_chip == _status_v4.rotulo_etapa(str(c["etapa"])), "status objetivo real em %s" % c["etapa"])
		if c["etapa"] == "proposta":
			_verificar(g != "contratado", "proposta não é contratado")
		if c["etapa"] == "sem_resposta":
			_verificar(g != "nao_selecionado", "ghosting não vira rejeição")
		var data: Label = card.find_child("Data", true, false)
		_verificar(data != null and (data.text.begins_with("Atualizada") or data.text.begins_with("Candidatura")), "data rotulada")
	var esperados := {"todos": true}
	for c in s.candidaturas:
		var g2: String = _status_v4.grupo(str(c["etapa"]))
		esperados[g2 if g2 != "" else "outros"] = true
	var opcoes: Array = app.opcoes_status()
	_verificar(opcoes.size() == esperados.size() and esperados.keys().all(func(k): return opcoes.has(k)), "filtro só com os grupos atingidos (%s)" % str(opcoes))
	_verificar(opcoes.has("proxima_etapa") and opcoes.has("nao_selecionado") and opcoes.has("contratado"), "cenário cobre os grupos principais")
	await _capturar("10-candidaturas")
	# Humor estável: mesma frase ao rerenderizar.
	var frases := {}
	for c in s.candidaturas:
		frases[c["id"]] = _status_v4.frase(c)
	app.recarregar()
	await _acomodar()
	for c in s.candidaturas:
		var f: Label = app.card_candidatura(c["id"]).find_child("Frase", true, false)
		_verificar(f == null and frases[c["id"]] == "" or f != null and f.text == frases[c["id"]], "frase estável em %s" % c["id"])
	# Recarregar o save (ida e volta pelo JSON) mantém as frases.
	var recarregado := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	for c in recarregado.candidaturas:
		_verificar(_status_v4.frase(c) == frases[c["id"]], "frase igual depois de carregar o save")
	# Filtro de status.
	app.filtrar_status("contratado")
	await _acomodar()
	_verificar(app.cards_candidatura().size() == s.candidaturas.filter(func(c): return c["etapa"] == "contratada").size(), "filtro Contratado")
	app.filtrar_status("todos")
	await _acomodar()
	# Detalhe da candidatura no mesmo painel.
	var id_teste: String = ids[0] if not ids.is_empty() else s.candidaturas[0]["id"]
	app.abrir_candidatura(id_teste)
	await _acomodar()
	_verificar(app.modo() == "detalhe_candidatura" and app.candidatura_aberta() == id_teste, "detalhe da candidatura no painel")
	var corpo_textos: Array = app.detalhe_rolagem().find_children("*", "Label", true, false).map(func(r): return str(r.text))
	_verificar(corpo_textos.any(func(t): return t.begins_with("Candidatura enviada em")), "histórico só com dados reais")
	_verificar(not corpo_textos.any(func(t): return t.contains("Entrevista em")), "sem entrevista inventada")
	_verificar(app.detalhe_rolagem().find_child("Lacuna", true, false) != null, "lacuna de histórico declarada")
	_verificar(app.estado_rodape()["acao_id"] == "teste", "ação real do teste disponível")
	await _capturar("11-detalhe-candidatura")
	# Salário "A combinar": escondido no processo, revelado só na proposta.
	var c_teste: Dictionary = ProcessoSeletivo.candidatura(s, id_teste)
	var oculto_antes := bool(c_teste.get("salario_oculto", false))
	var proposta_antes: Dictionary = c_teste.get("proposta", {})
	c_teste["salario_oculto"] = true
	c_teste["proposta"] = {}
	app.voltar()
	await _acomodar()
	app.abrir_candidatura(id_teste)
	await _acomodar()
	var rot_salario: Label = app.detalhe_rolagem().find_child("SalarioCandidatura", true, false)
	_verificar(rot_salario != null and rot_salario.text == "Salário da vaga: A combinar", "salário oculto não aparece antes da proposta")
	c_teste["proposta"] = (c_teste["condicoes"] as Dictionary).duplicate(true)
	app.voltar()
	await _acomodar()
	app.abrir_candidatura(id_teste)
	await _acomodar()
	rot_salario = app.detalhe_rolagem().find_child("SalarioCandidatura", true, false)
	_verificar(rot_salario != null and rot_salario.text.begins_with("Salário, revelado só na proposta: ") and not rot_salario.text.contains("A combinar"), "salário revelado só na proposta")
	await _capturar("11b-salario-revelado-na-proposta")
	c_teste["salario_oculto"] = oculto_antes
	c_teste["proposta"] = proposta_antes
	app.voltar()
	await _acomodar()
	app.abrir_candidatura(id_teste)
	await _acomodar()
	await _tecla("ui_cancel")
	_verificar(app.modo() == "candidaturas", "Esc volta às candidaturas")
	await _tecla("ui_cancel")
	_verificar(app.modo() == "vagas" and _celular.painel_aberto(), "Esc volta às vagas")

	# ---------- Troca de app, painel x celular ----------
	_celular.selecionar_app("banco")
	await _acomodar()
	_verificar(_celular.app_atual() == "banco" and _celular.rect_telefone() == TELEFONE, "Banco troca o conteúdo do mesmo painel")
	_verificar(_celular.get_node("Camada/Overlay/Palco/Painel/ConteudoCheio").get_child_count() == 0, "painel não acumula apps")
	_verificar(_celular.get_node("Camada/Overlay/Palco/Painel/Conteudo").get_child_count() == 1, "um app por vez")
	var banco: Control = _app()
	_verificar(banco.size == Vector2(536, 204), "app legado na área segura 536×204")
	await _capturar("12-banco")
	_celular.selecionar_app("empregos")
	await _acomodar()
	await _capturar("13-contratos")
	_celular.selecionar_app("vagas")
	await _acomodar()
	var mesmo: Control = _app()
	_celular.selecionar_app("vagas")
	await _acomodar()
	_verificar(_app() == mesmo, "tocar no app aberto não remonta o painel")
	await _tecla("ui_cancel")
	_verificar(not _celular.painel_aberto() and is_instance_valid(_celular) and _celular.aberto(), "Esc fecha só o painel")
	await _tecla("ui_cancel")
	await _assentar()
	var sobrou := root.get_children().filter(func(n): return n.has_method("abrir_app") and not n.is_queued_for_deletion())
	_verificar(sobrou.is_empty(), "Esc final fecha o celular")

	# Clique rápido em vários apps.
	await _abrir_celular()
	for rotulo in ["Linkadão", "Banco", "Mensagens", "Linkadão", "Agenda", "Saúde"]:
		_botao_home(rotulo).pressed.emit()
	await _acomodar()
	_verificar(_celular.app_atual() == "saude", "cliques rápidos terminam no último app")
	var filhos: int = _celular.get_node("Camada/Overlay/Palco/Painel/Conteudo").get_child_count() + _celular.get_node("Camada/Overlay/Palco/Painel/ConteudoCheio").get_child_count()
	_verificar(filhos == 1, "um único painel depois de cliques rápidos")
	await _capturar("14-saude")
	_celular.fechar()
	await _assentar()

	# Reduzir movimento: painel entra sem deslize.
	_settings.reduzir_movimento = true
	await _abrir_celular()
	_celular.selecionar_app("vagas")
	await _acomodar(1)
	var painel_no: Control = _celular.get_node("Camada/Overlay/Palco/Painel")
	_verificar(painel_no.position == PAINEL.position and painel_no.modulate.a == 1.0, "reduzir movimento: painel sem transição")
	_celular.fechar()
	await _acomodar(2)
	_settings.reduzir_movimento = false

	# Abrir e fechar várias vezes.
	for i in 8:
		await _abrir_celular()
		_celular.selecionar_app("vagas")
		await _acomodar(2)
		_celular.fechar()
		await _assentar()
	var abertos := root.get_children().filter(func(n): return n.has_method("abrir_app") and not n.is_queued_for_deletion())
	_verificar(abertos.is_empty(), "nenhum celular sobra aberto")

	# Proporções: telefone e painel inteiros na tela.
	for tamanho in [Vector2i(844, 390), Vector2i(1688, 780), Vector2i(2400, 1080), Vector2i(1024, 768)]:
		root.size = tamanho
		await _abrir_celular()
		_celular.selecionar_app("vagas")
		await _acomodar()
		var visivel := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		_verificar(visivel.encloses(_celular.get_node("%Telefone").get_global_rect()), "telefone inteiro em %s" % str(tamanho))
		_verificar(visivel.encloses(_celular.get_node("%Painel").get_global_rect()), "painel inteiro em %s" % str(tamanho))
		_celular.fechar()
		await _assentar()
	root.size = Vector2i(844, 390)

	# Save antigo abre o Linkadão.
	_game.state = GameState.from_dict({"schema_version": 4, "nome": "Ana"})
	await _abrir_celular()
	_celular.selecionar_app("vagas")
	await _acomodar()
	_verificar(_app().cartoes().size() == _game.state.vagas.size(), "save antigo abre o Linkadão")
	_celular.fechar()
	await _acomodar(2)

	if _falhas.is_empty():
		print("Celular V4 e Linkadão V4: integração OK")
		quit(0)
	else:
		printerr("%d falha(s) no celular V4 / Linkadão V4" % _falhas.size())
		quit(1)
