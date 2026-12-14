extends SceneTree
## Integração real dos apps e seus limites. Não escreve no save do jogador.
## godot --headless -s tests/verificar_celular.gd
## Sem --headless, -- --capturas grava PNGs em /tmp/vida-de-dev-*.png.

var _falhas: Array[String] = []
var _game: Node
var _celular: Control


func _init() -> void:
	_rodar.call_deferred()


func _verificar(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
		printerr("FALHA: " + mensagem)


func _proposta(vaga_id: String) -> Dictionary:
	ProcessoSeletivo.candidatar(_game.state, Catalogo.vaga(vaga_id))
	var c := ProcessoSeletivo.situacao(_game.state, vaga_id)
	c["etapa"] = "entrevista"
	ProcessoSeletivo.registrar_entrevista(_game.state, c["id"], 100, 0)
	return c


func _acomodar() -> void:
	for i in 6:
		await process_frame


func _capturar(nome: String) -> void:
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await create_timer(2.6).timeout # espera o aviso temporário sair
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/vida-de-dev-%s.png" % nome)


func _limites(app: Control) -> void:
	var area := Rect2(app.global_position, Vector2(548, 204))
	for nome in ["_acao", "_recusar", "_rodape"]:
		var no: Control = app.get(nome)
		_verificar(area.encloses(no.get_global_rect()), nome + " dentro do celular")
	var rolagem: ScrollContainer = app.get("_corpo_rolagem")
	_verificar(area.encloses(rolagem.get_global_rect()), "texto rola dentro do celular")
	_verificar(rolagem.get_global_rect().end.y <= app.get("_rodape").global_position.y, "texto não cobre botões")


func _rodar() -> void:
	create_timer(20.0).timeout.connect(func():
		printerr("Verificação da interface excedeu 20 segundos.")
		quit(1))
	# Substitui apenas a escrita em disco durante este processo de teste.
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	_verificar(memoria.reload() == OK, "stub de save carrega")
	root.get_node("SaveSystem").set_script(memoria)
	_game = root.get_node("Game")
	_game.state = Simulation.nova_partida({"semente": 42})
	_game.rodando = false
	root.get_node("Settings").reduzir_movimento = true
	root.size = Vector2i(844, 390)
	_celular = load("res://scenes/celular/celular.tscn").instantiate()
	root.add_child(_celular)
	_celular.abrir_app("empregos")
	await _acomodar()
	_verificar(_celular._app.subtitulo() == "Open to boleto", "app sem emprego")
	await _capturar("sem-emprego")
	var a := _proposta("technorte_jr")
	var b := _proposta("kaboom_jr")
	# Remove o e-mail: a proposta precisa continuar acessível pelo app Empregos.
	ProcessoSeletivo.excluir_mensagem(_game.state, _game.state.mensagens[0]["id"])
	_celular.abrir_proposta(a["id"])
	await _acomodar()
	var app: Control = _celular._app
	_verificar(not app.get("_apagar").visible, "proposta sem e-mail não oferece apagar")
	_verificar(app.get("_acao").visible and app.get("_recusar").visible, "botões de proposta disponíveis")
	_verificar(str(app.get("_texto").text).contains("R$ 3.200,00"), "salário revelado")
	_limites(app)
	await _capturar("proposta")
	app.get("_acao").pressed.emit()
	await _acomodar()
	_verificar(_game.state.emprego.get("candidatura", "") == a["id"], "botão contrata")
	_verificar(_celular._app.titulo() == "EMPREGOS", "aceitar abre Empregos")
	_verificar(b["etapa"] == "proposta", "outra proposta continua aberta")
	app = _celular._app
	var chefe: Control = app.get("_chefe")
	var posicao := chefe.position
	await _acomodar()
	_verificar(chefe.position == posicao, "reduzir movimento mantém retrato parado")
	await _capturar("emprego")
	# Textos longos e troca de emprego não podem empurrar o rodapé para fora.
	b["empresa"] = "Consultoria de Sistemas Corporativos e Reuniões Intermináveis"
	_celular.abrir_proposta(b["id"])
	await _acomodar()
	app = _celular._app
	_verificar(app.get("_acao").text == "Aceitar troca", "troca explicitada no botão")
	_verificar(str(app.get("_texto").text).contains("você sai da TechNorte"), "troca explicada no texto")
	_limites(app)
	await _capturar("troca")
	app.get("_recusar").pressed.emit()
	await _acomodar()
	_verificar(b["etapa"] == "proposta_recusada", "botão recusa")
	_verificar(_game.state.emprego.get("candidatura", "") == a["id"], "recusar mantém emprego")
	var c := _proposta("itaqua_jr")
	_celular.abrir_proposta(c["id"])
	_game.state.dia = 3
	_game.state.minuto = GameClock.FIM_DIA
	_game.dormir()
	await _acomodar()
	_celular.abrir_proposta(c["id"])
	await _acomodar()
	_verificar(not _celular._app.get("_acao").visible, "expiração remove aceitar com app aberto")
	_verificar(not _celular._app.get("_recusar").visible, "expiração remove recusar")
	# Também monta a versão animada e verifica que há movimento.
	root.get_node("Settings").reduzir_movimento = false
	_celular.abrir_app("empregos")
	await create_timer(0.8).timeout
	_verificar(_celular._app.get("_chefe").position.y != 2, "retrato animado respira")
	print("Interface do celular: %d falhas" % _falhas.size())
	_celular.queue_free()
	await process_frame
	quit(0 if _falhas.is_empty() else 1)
