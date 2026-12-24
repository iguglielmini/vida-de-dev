extends SceneTree
## Correções candidatas da quitinete jogável.
## godot --headless -s tests/verificar_moradias_v11.gd
## Com janela: godot -s tests/verificar_moradias_v11.gd -- --capturas

var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)


func acomodar() -> void:
	for i in 8:
		await process_frame


func captura(nome: String) -> void:
	await acomodar()
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var pasta := "res://_arquivo_local/relatorios_validacao/moradias_v11/depois"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
		var img := root.get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path(pasta + "/%s.png" % nome))
		img.save_png("/tmp/moradias-v11-depois-%s.png" % nome)


func gravar_quadro(pasta: String, indice: int) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(pasta.path_join("quadro_%04d.png" % indice))


func rodar() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	var game := root.get_node("Game")
	game.state = Simulation.nova_partida({
		"semente": 11,
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
	})
	game.rodando = false
	root.get_node("Settings").reduzir_movimento = false

	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await acomodar()
	var quarto = casa.get_node("%Quarto")
	var moradores = casa.get_node("%Moradores")
	verificar(quarto != null, "casa usa compositor")
	verificar(moradores._pet != null, "pet na casa")
	verificar(moradores.area_passeio.size.x > 80.0, "faixa de passeio")

	var pecas := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	var agua := _peca(pecas, "agua")
	var comida := _peca(pecas, "comida")
	var caixas := _peca(pecas, "caixas")
	var vis_agua := CatalogoMoradiasV1.retangulo_visivel_fonte(agua)
	var vis_comida := CatalogoMoradiasV1.retangulo_visivel_fonte(comida)
	var vis_caixas := CatalogoMoradiasV1.retangulo_visivel_fonte(caixas)
	verificar(vis_comida.position.x - vis_agua.end.x >= 12.0, "potes separados")
	verificar(vis_agua.end.y == vis_comida.end.y, "potes no mesmo piso")
	verificar(vis_caixas.end.y >= 358.0, "caixas no piso")
	verificar(vis_caixas.end.x < 904.0, "porta livre")

	await captura("casa-quitinete-dia")
	for par in [["manha", 7 * 60 + 30], ["dia", 12 * 60], ["tarde", 17 * 60 + 30], ["noite", 21 * 60]]:
		game.state.minuto = int(par[1])
		game.tempo_mudou.emit(game.state)
		await acomodar()
		verificar(quarto.periodo_atual() == str(par[0]), "período " + str(par[0]))
		await captura("casa-" + str(par[0]))

	game.state.minuto = 12 * 60
	game.tempo_mudou.emit(game.state)
	await acomodar()

	var origem: Vector2 = moradores._pe_do_pet()
	moradores._colocar_pet(origem)
	moradores._pe_pet_logico = origem
	for fps in [30, 60, 120, 144]:
		moradores._colocar_pet(origem)
		var alvo := Vector2(clampf(origem.x + 48.0, moradores.area_passeio.position.x, moradores.area_passeio.end.x), origem.y)
		if absf(alvo.x - origem.x) < 24.0:
			alvo.x = clampf(origem.x - 48.0, moradores.area_passeio.position.x, moradores.area_passeio.end.x)
		verificar(moradores._rota.iniciar(fps, PackedVector2Array([alvo]), 40.0), "rota %d fps" % fps)
		moradores._andando = true
		var dt := 1.0 / float(fps)
		var passos := 0
		while moradores._rota.em_rota() and passos < fps * 4:
			var pe: Vector2 = moradores._pe_do_pet()
			var passo: Vector2 = moradores._limitar_passeio(moradores._rota.avancar(pe, dt, false))
			moradores._colocar_pet(passo)
			passos += 1
		verificar(moradores._pe_do_pet().distance_to(alvo) < 1.0, "chegou a %d fps" % fps)
		verificar(moradores._pe_do_pet().distance_to(origem) > 20.0, "deslocou a %d fps" % fps)
	moradores._colocar_pet(origem)
	moradores._rota.iniciar(144, PackedVector2Array([origem + Vector2(40, 0)]), 40.0)
	var pe_frac: Vector2 = moradores._rota.avancar(moradores._pe_do_pet(), 1.0 / 144.0, false)
	moradores._colocar_pet(pe_frac)
	verificar(absf(moradores._pe_do_pet().x - origem.x) > 0.2, "passo fracionário a 144 fps")
	verificar(absf(moradores._pe_do_pet().x - origem.x) < 0.4, "passo de 40/144 px")

	moradores._colocar_pet(origem)
	var x0: float = moradores._pe_do_pet().x
	var destino := Vector2(clampf(x0 + 64.0, moradores.area_passeio.position.x, moradores.area_passeio.end.x), origem.y)
	if absf(destino.x - x0) < 24.0:
		destino.x = clampf(x0 - 64.0, moradores.area_passeio.position.x, moradores.area_passeio.end.x)
	moradores._rota.iniciar(91, PackedVector2Array([destino]), 40.0)
	moradores._andando = true
	moradores._pet.tocar("andar")
	var andou := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 2500:
		await process_frame
		if absf(moradores._pe_do_pet().x - x0) > 8.0:
			andou = true
			break
	verificar(andou, "cachorro percorre a faixa")
	verificar(moradores._pet.acao_atual() == "andar" or andou, "passada acompanha o deslocamento")
	var logico: Vector2 = moradores._pe_do_pet()
	verificar(logico.distance_to(moradores._pet.position + CatalogoPets.ANCORA) <= 1.5, "visual acompanha o lógico")

	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		var pasta_gif := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/moradias_v11/quadros")
		DirAccess.make_dir_recursive_absolute(pasta_gif)
		var indice := 0
		var inicio := Time.get_ticks_msec()
		while Time.get_ticks_msec() - inicio < 16000:
			await process_frame
			if indice % 4 == 0:
				await gravar_quadro(pasta_gif, indice >> 2)
			indice += 1
		print("quadros gif=", (indice >> 2))

	casa.queue_free()
	print("Moradias V1.1: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)


func _peca(pecas: Array, slot: String) -> Dictionary:
	for peca in pecas:
		if str(peca["slot"]) == slot:
			return peca
	return {}
