extends SceneTree
## Integração real do Linkadão V1 dentro do celular. Não escreve no save do jogador.
## godot --headless -s tests/verificar_linkadao.gd
## Com janela: godot -s tests/verificar_linkadao.gd -- --capturas
## As capturas vão para _arquivo_local/relatorios_validacao/linkadao/ (fora do Git).
## Não cite a classe Celular aqui: ela usa os autoloads, que ainda não existem quando o
## script do -s compila. O celular é sempre carregado pela cena.

const PASTA := "res://_arquivo_local/relatorios_validacao/linkadao/"
const AREA := Vector2(548, 204)

var _falhas: Array[String] = []
var _game: Node
var _settings: Node
var _celular: Control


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
		await create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		var pasta := ProjectSettings.globalize_path(PASTA)
		DirAccess.make_dir_recursive_absolute(pasta)
		root.get_texture().get_image().save_png(pasta + nome + ".png")


func _app() -> Control:
	return _celular._app


func _dentro(no: Control, mensagem: String) -> void:
	var area := Rect2(_app().global_position, AREA).grow(1)
	_verificar(area.encloses(no.get_global_rect()), "%s (%s dentro de %s)" % [mensagem, str(no.get_global_rect()), str(area)])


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


func _rodar() -> void:
	create_timer(60.0).timeout.connect(func():
		printerr("Verificação do Linkadão excedeu 60 segundos.")
		quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	_verificar(memoria.reload() == OK, "stub de save carrega")
	root.get_node("SaveSystem").set_script(memoria)
	_game = root.get_node("Game")
	_settings = root.get_node("Settings")
	_game.state = Simulation.nova_partida({"semente": 42, "regiao_grupo": "brasil", "regiao_lugar": "Paraíba"})
	_game.state.nome = "Ítalo"
	_game.rodando = false
	_settings.reduzir_movimento = false
	root.size = Vector2i(844, 390)

	await _abrir_celular()
	await _capturar("02-inicio-celular")
	_celular.abrir_app("vagas")
	await _acomodar()
	var app := _app()
	_verificar(app.titulo() == "LINKADÃO", "título do app")
	_verificar(_celular.get_node("Camada/Overlay/Palco/Paisagem/Tela/Cabecalho/MarcaApp").visible, "marca do Linkadão no cabeçalho")
	_verificar(app.subtitulo().contains("Ítalo") and app.subtitulo().contains("%d vagas" % _game.state.vagas.size()), "nome e quantidade de vagas")
	_verificar(app.cartoes().size() == _game.state.vagas.size(), "um cartão por vaga")
	_verificar(app.get("_ponto_novas").visible, "indicador de vagas novas")
	_dentro(app.get("_lista_rolagem"), "lista dentro do celular")
	for cartao in app.cartoes():
		_verificar(cartao.size.x <= AREA.x, "cartão cabe no celular")
	await _capturar("03-linkadao-inicio")

	# Teclado: o primeiro cartão começa focado e destacado; seta para baixo anda; Enter abre.
	var primeiro: CartaoOportunidade = app.primeiro_foco()
	primeiro.grab_focus()
	await _acomodar()
	_verificar(primeiro.destacado(), "seleção destacada")
	var segundo := primeiro.find_valid_focus_neighbor(SIDE_BOTTOM)
	_verificar(segundo is CartaoOportunidade and segundo != primeiro, "seta para baixo vai ao próximo cartão")
	await _tecla("ui_down")
	_verificar(root.gui_get_focus_owner() == segundo, "foco desceu pelo teclado")
	_verificar(not primeiro.destacado() and segundo.destacado(), "destaque acompanha o foco")
	await _capturar("04-listagem")
	await _tecla("ui_accept")
	_verificar(app.detalhe() != null, "Enter abre o detalhe")
	var id_detalhe: String = app.detalhe().oportunidade["id"]
	await _tecla("ui_cancel")
	_verificar(app.detalhe() == null and _celular._app == app, "Esc volta à lista sem sair do app")
	_verificar(root.gui_get_focus_owner() == app.cartao(id_detalhe), "foco volta ao cartão aberto")

	# Toque: o mesmo botão responde ao clique do dedo.
	var cartao_toque: CartaoOportunidade = app.cartoes()[0]
	var toque := InputEventScreenTouch.new()
	toque.position = cartao_toque.get_global_rect().get_center()
	toque.pressed = true
	Input.parse_input_event(toque)
	await _acomodar(2)
	toque = toque.duplicate()
	toque.pressed = false
	Input.parse_input_event(toque)
	await _acomodar()
	_verificar(app.detalhe() != null, "toque abre o detalhe")
	if app.detalhe():
		app.fechar_detalhe()
		await _acomodar()

	# Detalhe de empresa brasileira e de empresa internacional.
	var vaga_br: Dictionary = _game.state.vagas[0]
	app.abrir_detalhe(vaga_br["id"])
	await _acomodar()
	var det: DetalheOportunidade = app.detalhe()
	_dentro(det.rolagem(), "texto do detalhe rola dentro do celular")
	_dentro(det.rodape(), "rodapé do detalhe dentro do celular")
	_verificar(det.rolagem().get_global_rect().end.y <= det.rodape().global_position.y + 1, "texto não cobre os botões")
	_verificar(det.botao_acao().visible and det.botao_acao().text == "Candidatar ▶", "botão de candidatura")
	var textos := det.find_children("*", "Label", true, false).map(func(r): return r.text)
	var empresa := CatalogoLinkadao.empresa(vaga_br["empresa_id"])
	for item in empresa["vantagens"] + empresa["onus"]:
		_verificar(textos.has(item), "detalhe mostra " + item)
	_verificar(textos.has("\"%s\"" % empresa["frase_recrutamento"]), "frase satírica")
	await _capturar("06-detalhe-empresa-brasileira")
	app.fechar_detalhe()
	await _acomodar()

	var internacional := Simulation.nova_partida({"semente": 9, "regiao_grupo": "europa", "regiao_lugar": "Alemanha"})
	var partida: GameState = _game.state
	_game.state = internacional
	_celular.abrir_app("vagas")
	await _acomodar()
	app = _app()
	app.abrir_detalhe(internacional.vagas[0]["id"])
	await _acomodar()
	_verificar(app.detalhe().oportunidade["regiao"] != "Brasil", "empresa internacional")
	_verificar(app.detalhe().oportunidade["salario_texto"].contains("€") or internacional.vagas[0].get("salario_oculto", false), "moeda da região do jogador")
	await _capturar("07-detalhe-empresa-internacional")
	_game.state = partida
	_celular.abrir_app("vagas")
	await _acomodar()
	app = _app()

	# Candidatura: popup de sucesso, estado novo no cartão e nenhum duplicado.
	app.abrir_detalhe(vaga_br["id"])
	await _acomodar()
	det = app.detalhe()
	var antes: int = _game.state.candidaturas.size()
	det.botao_acao().pressed.emit()
	await _acomodar()
	_verificar(_game.state.candidaturas.size() == antes + 1, "candidatura criada pelo ProcessoSeletivo")
	var popup: PopupNotificacao = _celular.popup()
	_verificar(popup != null and popup.aberto() and popup.titulo_atual() == "Candidatura enviada", "popup de candidatura enviada")
	_verificar(not det.botao_acao().visible, "botão some depois de enviar")
	_verificar(popup.get_global_rect().size.x >= 500, "popup central legível")
	await _capturar("08-confirmacao-candidatura")
	popup.fechar()
	await _acomodar()
	app.executar("candidatar", vaga_br["id"])
	await _acomodar()
	_verificar(popup.aberto() and popup.titulo_atual() == "Candidatura já realizada", "aviso de candidatura duplicada")
	_verificar(_game.state.candidaturas.size() == antes + 1, "duplicada não cria outra")
	await _capturar("11-popup-erro")
	popup.fechar()
	await _acomodar()
	app.fechar_detalhe()
	await _acomodar()
	_verificar(app.cartao(vaga_br["id"]).estado_texto() == "✓ Enviada", "cartão mostra o estado")

	# Histórico.
	app.trocar_aba("candidaturas")
	await _acomodar()
	var linhas: Array = app.get("_lista").get_children()
	_verificar(linhas.size() == _game.state.candidaturas.size(), "uma linha por candidatura")
	await _capturar("09-historico-candidaturas")
	app.trocar_aba("vagas")
	await _acomodar()

	# Filtros, inclusive sem resultado.
	app.abrir_filtros()
	await _acomodar()
	var painel: PainelFiltrosLinkadao = app.painel_filtros()
	_verificar(painel != null, "painel de filtros abre")
	_dentro(painel, "filtros dentro do celular")
	for campo in Linkadao.FILTROS:
		_verificar(painel.seletor(campo) != null and painel.seletor(campo).item_count >= 1, "filtro " + campo)
	await _capturar("05-filtros")
	var nivel := painel.seletor("nivel")
	nivel.select(nivel.item_count - 1)
	painel.aplicado.emit(painel.filtros_escolhidos())
	await _acomodar()
	for c in app.cartoes():
		_verificar(c.oportunidade["nivel"] == app.filtros()["nivel"], "filtro aplicado")
	app.aplicar_filtros({"nivel": "senior", "stack": "nao_existe"})
	await _acomodar()
	_verificar(app.cartoes().is_empty() and app.texto_vazio() == CatalogoLinkadao.texto("vazio.filtro"), "estado sem resultados")
	_verificar(popup.aberto() and popup.titulo_atual() == "Nenhuma vaga encontrada", "popup sem resultados")
	popup.fechar()
	await _acomodar()
	await _capturar("10-sem-resultados")
	app.limpar_filtros()
	await _acomodar()
	_verificar(app.cartoes().size() == _game.state.vagas.size(), "limpar volta a lista inteira")

	# Busca e textos longos.
	app.buscar("nada que exista")
	await _acomodar()
	_verificar(app.cartoes().is_empty(), "busca sem resultado")
	app.limpar_filtros()
	_game.state.vagas[1]["empresa"] = "Consultoria de Sistemas Corporativos e Reuniões Intermináveis LTDA"
	_game.state.vagas[1]["cargo"] = "Unicórnio Engenheiro de Plataforma Full Stack Sênior Especialista Generalista"
	_game.state.vagas[1]["descricao"] = [("Frase muito longa ").repeat(30)]
	app.recarregar()
	await _acomodar()
	var longo: CartaoOportunidade = app.cartao(_game.state.vagas[1]["id"])
	_verificar(longo.size.x <= AREA.x and longo.size.y <= CartaoOportunidade.ALTURA + 1, "nome extenso não estica o cartão")
	app.abrir_detalhe(_game.state.vagas[1]["id"])
	await _acomodar()
	det = app.detalhe()
	_dentro(det.rodape(), "descrição extensa não empurra o rodapé")
	_verificar(det.rolagem().get_v_scroll_bar().max_value > det.rolagem().size.y, "descrição extensa rola")
	app.fechar_detalhe()

	# Lista sem nenhuma vaga.
	var cheias: Array[Dictionary] = _game.state.vagas.duplicate()
	_game.state.vagas.clear()
	app.recarregar()
	await _acomodar()
	_verificar(app.texto_vazio() == CatalogoLinkadao.texto("vazio.feed"), "feed vazio")
	_game.state.vagas = cheias
	app.recarregar()

	# Save antigo (vagas sem empresa do catálogo).
	_game.state = GameState.from_dict({"schema_version": 4, "nome": "Ana"})
	_celular.abrir_app("vagas")
	await _acomodar()
	_verificar(_app().cartoes().size() == _game.state.vagas.size(), "save antigo abre o Linkadão")
	_game.state = partida

	# Reduzir movimento: nada pisca nem desliza.
	_settings.reduzir_movimento = true
	_celular.abrir_app("vagas")
	await _acomodar()
	app = _app()
	var ponto: Label = app.get("_ponto_novas")
	await create_timer(0.3).timeout
	_verificar(ponto.modulate.a == 1.0, "indicador parado com reduzir movimento")
	app.abrir_detalhe(_game.state.vagas[0]["id"])
	await _acomodar(1)
	_verificar(app.detalhe().position == Vector2.ZERO and app.detalhe().modulate.a == 1.0, "detalhe entra sem deslizar")
	await _capturar("12-reduzir-movimento")
	app.fechar_detalhe()

	# Abrir e fechar o celular várias vezes.
	_celular.fechar()
	await _acomodar()
	for i in 8:
		await _abrir_celular()
		_celular.abrir_app("vagas")
		await _acomodar(2)
		_celular.fechar()
		await _acomodar(2)
	var abertos := root.get_children().filter(func(n): return n.has_method("abrir_app") and not n.is_queued_for_deletion())
	_verificar(abertos.is_empty(), "nenhum celular sobra aberto")

	# Proporções de tela: o celular fica centralizado e inteiro.
	for tamanho in [Vector2i(844, 390), Vector2i(1688, 780), Vector2i(2400, 1080), Vector2i(1024, 768)]:
		root.size = tamanho
		await _abrir_celular()
		_celular.abrir_app("vagas")
		await _acomodar()
		var tela: Control = _celular.get_node("Camada/Overlay/Palco/Paisagem/Tela")
		var visivel := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		_verificar(visivel.encloses(tela.get_global_rect()), "tela do celular inteira em %s" % str(tamanho))
		_celular.fechar()
		await _acomodar(2)
	root.size = Vector2i(844, 390)

	if _falhas.is_empty():
		print("Linkadão: integração OK")
		quit(0)
	else:
		printerr("%d falha(s) no Linkadão" % _falhas.size())
		quit(1)
