extends SceneTree
## Capturas e quadros da casa jogável V3B.1.
## godot -s tests/capturar_moradia_v3b.gd

var pasta := ""
var quadros := ""
var _indice := {}


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 2) -> void:
	for i in n:
		await process_frame


func salvar(nome: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(pasta + nome)


func gravar(sub: String, indice: int) -> void:
	await process_frame
	var dir := quadros.path_join(sub)
	DirAccess.make_dir_recursive_absolute(dir)
	root.get_texture().get_image().save_png(dir.path_join("quadro_%04d.png" % indice))


func _partida(pet: Dictionary, personagem: Dictionary, minuto: int, chegada: bool) -> void:
	var game: Node = root.get_node("Game")
	game.state = Simulation.nova_partida({
		"personagem": personagem,
		"pet": pet,
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
	})
	game.state.minuto = minuto
	game.chegada_pendente = chegada
	game.rodando = false
	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true


func _casa() -> Control:
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	return casa


func _gravar_por(sub: String, duracao_ms: int, passo: int, casa: Control = null, ate_fim_chegada := false) -> void:
	var i := 0
	var t0 := Time.get_ticks_msec()
	if not _indice.has(sub):
		_indice[sub] = 0
	while Time.get_ticks_msec() - t0 < duracao_ms:
		if i % passo == 0:
			await gravar(sub, int(_indice[sub]))
			_indice[sub] = int(_indice[sub]) + 1
		else:
			await process_frame
		i += 1
		if ate_fim_chegada and casa != null and i > 24 and not casa.get_node("%Moradores").em_chegada():
			break
	print("captura ", sub, " quadros=", _indice[sub])


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("captura precisa de janela")
		quit(1)
		return
	create_timer(160).timeout.connect(func():
		printerr("captura v3b1 estourou o tempo")
		quit(1)
	)
	pasta = ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/moradia_v3b1/")
	quadros = pasta.path_join("quadros")
	DirAccess.make_dir_recursive_absolute(pasta)
	DirAccess.make_dir_recursive_absolute(quadros)
	root.size = Vector2i(844, 390)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	var v3a := CatalogoCaminhadaV3A.aparencia_piloto("m")
	var v3b := CatalogoCaminhadaV3B.aparencia_piloto()
	var pug := {"tipo": "cachorro", "raca": "pug", "nome": "Pug"}

	_partida(pug, v3a, 7 * 60 + 30, false)
	var casa := _casa()
	await acomodar(10)
	await salvar("quitinete-manha.png")
	casa.queue_free()
	await acomodar(4)

	_partida(pug, v3a, 17 * 60 + 30, false)
	casa = _casa()
	await acomodar(10)
	await salvar("quitinete-tarde.png")
	casa.queue_free()
	await acomodar(4)

	_partida(pug, v3a, 21 * 60, false)
	casa = _casa()
	await acomodar(10)
	await salvar("quitinete-noite.png")
	casa.queue_free()
	await acomodar(4)

	_partida(pug, v3b, 12 * 60, false)
	casa = _casa()
	await acomodar(10)
	await salvar("quitinete-v3b-barba-oculos.png")
	casa.queue_free()
	await acomodar(4)

	_partida(pug, v3a, 12 * 60, true)
	casa = _casa()
	await acomodar(4)
	await _gravar_por("entrada", 20000, 3, casa, true)
	casa.queue_free()
	await acomodar(4)

	_partida(pug, v3a, 12 * 60, false)
	casa = _casa()
	await acomodar(8)
	var moradores = casa.get_node("%Moradores")
	var quarto = casa.get_node("%Quarto")
	quarto.definir_quadro_porta(0)
	for q in 7:
		quarto.definir_quadro_porta(q)
		moradores._definir_porta(q)
		await gravar("abrir", q)
		await acomodar(3)
	for q in range(6, -1, -1):
		quarto.definir_quadro_porta(q)
		moradores._definir_porta(q)
		await gravar("fechar", 6 - q)
		await acomodar(3)

	for passo in [Vector2(-56, 0), Vector2(56, 0), Vector2(0, 22), Vector2(0, -22)]:
		moradores.ir_para(moradores.pe_do_personagem() + passo)
		await _gravar_por("quatro", 1400, 2)
	await salvar("caminhada-quatro-direcoes.png")

	moradores.ir_para(Vector2(305, 310))
	await _gravar_por("colisao", 2500, 2)
	await salvar("colisoes-mobilia.png")

	moradores._destino_jogador = false
	await _gravar_por("circulacao", 8000, 3)
	casa.queue_free()
	await acomodar(4)

	_partida({}, v3a, 12 * 60, false)
	casa = _casa()
	await acomodar(8)
	moradores = casa.get_node("%Moradores")
	moradores.ir_para(moradores.pe_do_personagem() + Vector2(-70, 0))
	await _gravar_por("sem-pet", 4000, 2)
	casa.queue_free()

	print("capturas v3b1 em ", pasta)
	quit()
