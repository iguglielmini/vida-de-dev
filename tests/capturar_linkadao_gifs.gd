extends SceneTree
## Quadros reais das animações do Linkadão V1, para montar GIFs. Precisa de janela.
## godot -s tests/capturar_linkadao_gifs.gd
## Depois: python3 tools/montar_gifs_linkadao.py
## Saída: _arquivo_local/relatorios_validacao/linkadao/gif_quadros/<sequencia>/NN.png (fora do Git).

const PASTA := "res://_arquivo_local/relatorios_validacao/linkadao/gif_quadros/"

var _pasta := ""
var _game: Node


func _init() -> void:
	_rodar.call_deferred()


func _quadros(sequencia: String, n: int, passo := 2) -> void:
	var dir := _pasta + sequencia + "/"
	DirAccess.make_dir_recursive_absolute(dir)
	for i in n:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "%02d.png" % i)
		for j in passo:
			await process_frame


func _esperar(n := 6) -> void:
	for i in n:
		await process_frame


func _rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Os GIFs precisam de janela: rode sem --headless.")
		quit(1)
		return
	_pasta = ProjectSettings.globalize_path(PASTA)
	DirAccess.make_dir_recursive_absolute(_pasta)
	root.size = Vector2i(844, 390)
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	memoria.reload()
	root.get_node("SaveSystem").set_script(memoria)
	root.get_node("Settings").reduzir_movimento = false
	_game = root.get_node("Game")
	_game.state = Simulation.nova_partida({"semente": 42, "regiao_grupo": "brasil", "regiao_lugar": "Paraíba"})
	_game.state.nome = "Ítalo"
	_game.chegada_pendente = false
	_game.rodando = false

	# 1. Personagem em casa abre o celular (mãos e mangas na cor do personagem).
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await _esperar(30)
	await _quadros("01-abrir-celular", 3)
	casa.call("_abrir_celular")
	await _quadros("01-abrir-celular-anim", 14, 1)
	var celular: Celular = casa.get_node("Palco/Celular")

	# 2. Abre o Linkadão.
	celular.abrir_app("vagas")
	await _quadros("02-abrir-linkadao", 10, 1)
	var app: Control = celular._app

	# 3. Seleção destacada e indicador de vagas novas pulsando.
	app.primeiro_foco().grab_focus()
	await _quadros("03-selecao", 24, 3)

	# 4. Lista para detalhe e de volta.
	var vaga: Dictionary = _game.state.vagas[0]
	app.abrir_detalhe(vaga["id"])
	await _quadros("04-lista-para-detalhe", 10, 1)
	app.fechar_detalhe()
	await _quadros("05-detalhe-para-lista", 10, 1)

	# 5. Botão pressionado e candidatura enviada (popup e estado).
	app.abrir_detalhe(vaga["id"])
	await _esperar(12)
	var botao: Button = app.detalhe().botao_acao()
	botao.button_down.emit()
	await _quadros("06-candidatura", 3, 1)
	botao.button_up.emit()
	botao.pressed.emit()
	await _quadros("06-candidatura-enviada", 16, 1)
	celular.popup().fechar()
	await _quadros("07-popup-fecha", 10, 1)

	# 6. Filtros sem resultado e popup de aviso.
	app.fechar_detalhe()
	await _esperar(10)
	app.abrir_filtros()
	await _quadros("08-filtros", 8, 1)
	app.aplicar_filtros({"nivel": "senior", "stack": "nao_existe"})
	await _quadros("09-sem-resultado", 12, 1)
	celular.popup().fechar()
	await _esperar(12)
	app.limpar_filtros()

	# 7. Guardar o celular.
	celular.fechar()
	await _quadros("10-guardar-celular", 12, 1)

	# 8. Reduzir movimento: as mesmas trocas, sem deslizar.
	root.get_node("Settings").reduzir_movimento = true
	casa.call("_abrir_celular")
	await _esperar(4)
	celular = casa.get_node("Palco/Celular")
	celular.abrir_app("vagas")
	await _esperar(4)
	celular._app.abrir_detalhe(_game.state.vagas[1]["id"])
	await _quadros("11-reduzir-movimento", 6, 2)

	print("quadros em ", _pasta)
	quit(0)
