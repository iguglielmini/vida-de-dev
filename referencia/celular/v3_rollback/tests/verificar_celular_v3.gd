extends SceneTree
## Integração do Celular V3. Não escreve no save do jogador.
## godot --headless -s tests/verificar_celular_v3.gd
## Com janela: godot -s tests/verificar_celular_v3.gd -- --capturas

const PASTA := "res://_arquivo_local/relatorios_validacao/celular_v3/"
const APPS_ATIVOS := ["vagas", "empregos", "banco", "mensagens", "agenda", "saude", "trabalho", "transporte"]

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


func _acomodar(n := 8) -> void:
	for i in n:
		await process_frame


func _capturar(nome: String) -> void:
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		var pasta := ProjectSettings.globalize_path(PASTA)
		DirAccess.make_dir_recursive_absolute(pasta)
		root.get_texture().get_image().save_png(pasta + nome + ".png")


func _abrir() -> void:
	_celular = load("res://scenes/celular/celular.tscn").instantiate()
	root.add_child(_celular)
	await _acomodar()


func _botao_home(rotulo: String) -> Button:
	for b in _celular.get_node("%TelaHome").find_children("*", "Button", true, false):
		if b.tooltip_text == rotulo:
			return b
	return null


func _rodar() -> void:
	create_timer(70.0).timeout.connect(func() -> void:
		printerr("Verificação do Celular V3 excedeu 70 segundos.")
		quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	_verificar(memoria.reload() == OK, "stub de save")
	root.get_node("SaveSystem").set_script(memoria)
	_game = root.get_node("Game")
	_settings = root.get_node("Settings")
	_game.state = Simulation.nova_partida({"semente": 42})
	_game.rodando = false
	_settings.reduzir_movimento = true
	root.size = Vector2i(844, 390)

	await _abrir()
	_verificar(_celular.aberto(), "abre")
	_verificar(_celular.get_node("Camada") is CanvasLayer, "CanvasLayer")
	_verificar((_celular.get_node("Camada") as CanvasLayer).layer >= 10, "camada acima do HUD")
	_verificar(_celular.get_node_or_null("Camada/Palco/Mangas") == null, "sem mangas")
	_verificar(_celular.get_node("%Vertical").visible, "home vertical")
	_verificar(not _celular.get_node("%Paisagem").visible, "paisagem fechada na home")
	_verificar(_celular._app_id == "inicio", "começa na home")
	var hora_home: Label = _celular._app.get("_hora")
	_verificar(hora_home != null and hora_home.text == GameClock.formatar_hora(_game.state.minuto), "hora real")
	var bateria_home: Label = _celular._app.get("_bateria")
	_verificar(bateria_home != null and bateria_home.text == "%d%%" % _game.state.energia, "bateria real")
	_verificar(_botao_home("Linkadão") != null, "ícone Linkadão")
	_verificar(_botao_home("Contratos") != null, "ícone Contratos")
	_verificar(_botao_home("Linkadão").get_meta("app_id") == "vagas", "Linkadão usa id vagas")
	_verificar(_botao_home("Contratos").get_meta("app_id") == "empregos", "Contratos usa id empregos")
	for rotulo in ["Linkadão", "Contratos", "Mensagens", "Expediente", "Garagem", "Imóveis"]:
		var botao := _botao_home(rotulo)
		var achou := false
		for filho in botao.get_children():
			if filho is Label and str(filho.text) == rotulo:
				achou = true
				_verificar(filho.size.x <= 54.0, "rótulo cabe na célula: " + rotulo)
				_verificar(not filho.clip_text, "rótulo sem corte: " + rotulo)
		_verificar(achou, "rótulo visível " + rotulo)
	await _capturar("02-home-pagina-1")

	_botao_home("Imóveis").pressed.emit()
	await _acomodar()
	_verificar(_celular._app_id == "inicio", "Imóveis bloqueado não abre app")

	_celular._app.mostrar_pagina(1)
	await _acomodar()
	_verificar(_botao_home("Casa") != null, "página 2 Casa")
	_verificar(_botao_home("Mochila") != null, "página 2 Mochila")
	_verificar(_botao_home("AbreFácil") != null, "página 2 AbreFácil")
	_verificar(_botao_home("Estudos") != null, "página 2 Estudos")
	_verificar(_botao_home("Evolução") != null, "página 2 Evolução")
	_verificar(str(_botao_home("Estudos").get_meta("app_id")) == "", "Estudos sem rota")
	_botao_home("Estudos").pressed.emit()
	await _acomodar()
	_verificar(_celular._app_id == "inicio", "Estudos não instancia app")
	await _capturar("03-home-pagina-2")
	_celular._app.mostrar_pagina(0)
	await _acomodar()

	for id in APPS_ATIVOS:
		_celular.abrir_app(id)
		await _acomodar()
		_verificar(_celular._app_id == id, "abre " + id)
		_verificar(_celular.get_node("%Paisagem").visible, "paisagem em " + id)
		_verificar(_celular._app.size == Vector2(548, 204), "área 548×204 em " + id)
		var conteudo: Control = _celular.get_node("%Conteudo")
		_verificar(conteudo.get_global_rect().encloses(_celular._app.get_global_rect()), "app dentro do conteúdo " + id)
		await _capturar("app-" + id)

	_celular.abrir_app("vagas")
	await _acomodar()
	_verificar(_celular._app.titulo() == "LINKADÃO", "título Linkadão")
	_celular.abrir_app("empregos")
	await _acomodar()
	_verificar(_celular._app.titulo() == "EMPREGOS", "título Contratos/Empregos")

	_celular.abrir_app("inicio")
	await _acomodar()
	_verificar(_celular.pagina_home() == 0, "volta à página guardada")

	_celular.mostrar_popup("alerta", "Aviso", "Popup de teste.")
	await _acomodar()
	_verificar(_celular.popup() != null and _celular.popup().aberto(), "popup abre")
	_verificar(_celular.popup().get_parent() == _celular.get_node("Camada/Overlay"), "popup na camada do celular")
	_verificar(_celular.popup().size.x >= 800.0 and _celular.popup().size.y >= 380.0, "popup cobre a tela")
	await _capturar("popup")
	_celular.popup().fechar()
	await _acomodar()

	_celular.abrir_app("vagas")
	await _acomodar()
	_celular.abrir_app("inicio")
	await _acomodar()
	_verificar(_celular._app_id == "inicio", "voltar à home")

	var aparencia: Dictionary = _game.state.personagem.duplicate(true)
	_verificar(_celular.get_node("%Figura").get_child_count() == 1, "figura no overlay")
	var figura: FiguraPersonagem = _celular.get_node("%Figura").get_child(0)
	_verificar(figura.aparencia.get("roupa", "") == aparencia.get("roupa", ""), "roupa preservada")
	_verificar(figura.aparencia.get("altura", "") == aparencia.get("altura", ""), "altura preservada")

	_celular.fechar()
	await _acomodar()
	_verificar(not is_instance_valid(_celular) or _celular.is_queued_for_deletion(), "fecha")

	_settings.reduzir_movimento = false
	await _abrir()
	_celular.abrir_app("banco")
	await _acomodar()
	_verificar(_celular._app_id == "banco", "banco com movimento")
	_celular.fechar()
	await _acomodar(12)

	for tamanho in [Vector2i(844, 390), Vector2i(1688, 780)]:
		root.size = tamanho
		await _abrir()
		var vertical: Control = _celular.get_node("%Vertical")
		var visivel := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		_verificar(visivel.encloses(vertical.get_global_rect()), "home inteira em %s" % str(tamanho))
		_celular.abrir_app("vagas")
		await _acomodar()
		var paisagem: Control = _celular.get_node("%Paisagem")
		_verificar(visivel.encloses(paisagem.get_global_rect()), "app inteiro em %s" % str(tamanho))
		_celular.fechar()
		await _acomodar()
	root.size = Vector2i(844, 390)

	# Casa: sobreposição e input.
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await _acomodar(12)
	casa._abrir_celular()
	await _acomodar()
	_verificar(casa.has_node("Palco/Celular"), "casa abre celular")
	var overlay: Control = casa.get_node("Palco/Celular")
	var camada: CanvasLayer = overlay.get_node("Camada")
	_verificar(camada.layer > 0, "overlay em CanvasLayer")
	_verificar(overlay.get_node("%Figura").get_child_count() == 0, "casa não duplica a figura")
	var hud: Control = casa.get_node("Palco/Botoes")
	_verificar(hud.z_index >= 400, "HUD continua no mundo")
	overlay.abrir_app("vagas")
	await _acomodar()
	var app_rect: Rect2 = overlay._app.get_global_rect()
	_verificar(app_rect.size.x == 548.0, "app da casa em 548")
	await _capturar("casa-linkadao")
	casa._fechar_celular()
	await _acomodar()
	_verificar(not casa.has_node("Palco/Celular"), "casa fecha celular")
	casa.queue_free()
	await _acomodar()

	# Sem pet e com pet: a home abre nos dois casos.
	_game.state = Simulation.nova_partida({"semente": 7, "pet": {}})
	await _abrir()
	_verificar(_celular.aberto(), "abre sem pet")
	await _capturar("home-sem-pet")
	_celular.fechar()
	await _acomodar()

	_game.state = Simulation.nova_partida({"semente": 7, "pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"}})
	await _abrir()
	_verificar(_celular.aberto(), "abre com cão")
	await _capturar("home-cao")
	_celular.fechar()
	await _acomodar()

	_game.state.personagem["barba"] = true
	_game.state.personagem["barba_estilo"] = "longa"
	_game.state.personagem["oculos"] = true
	_game.state.personagem["cabelo"] = "cacheado"
	_game.state.personagem = Aparencia.normalizar(_game.state.personagem)
	await _abrir()
	var fig: FiguraPersonagem = _celular.get_node("%Figura").get_child(0)
	_verificar(str(fig.aparencia.get("barba_estilo", "")) == "longa", "barba preservada")
	_verificar(bool(fig.aparencia.get("oculos", false)), "óculos preservados")
	await _capturar("home-personalizado")
	_celular.fechar()
	await _acomodar()

	if _falhas.is_empty():
		print("Celular V3: integração OK")
		quit(0)
	else:
		printerr("%d falha(s) no Celular V3" % _falhas.size())
		quit(1)
