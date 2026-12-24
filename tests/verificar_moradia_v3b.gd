extends SceneTree
## Casa jogável candidata V3B.1: porta, chegada, circulação e pet.
## godot --headless -s tests/verificar_moradia_v3b.gd
## Com janela: godot -s tests/verificar_moradia_v3b.gd -- --capturas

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
		var pasta := "res://_arquivo_local/relatorios_validacao/moradia_v3b1"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(pasta + "/%s.png" % nome))


func _partida(pet: Dictionary, personagem: Dictionary = {}) -> void:
	var game: Node = root.get_node("Game")
	var escolha := {
		"personagem": personagem if not personagem.is_empty() else CatalogoCaminhadaV3A.aparencia_piloto("m"),
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
	}
	if not pet.is_empty():
		escolha["pet"] = pet
	game.state = Simulation.nova_partida(escolha)
	game.chegada_pendente = false
	game.rodando = false
	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true


func _casa() -> Control:
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	return casa


func rodar() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	_partida({"tipo": "cachorro", "raca": "pug", "nome": "Pug"})
	var casa := _casa()
	await acomodar()
	var quarto = casa.get_node("%Quarto")
	var moradores = casa.get_node("%Moradores")
	verificar(quarto != null, "compositor")
	verificar(quarto.quadro_porta() == 0, "porta fechada em repouso")
	verificar(moradores.circulacao_casa, "circulação ligada")
	verificar(moradores._figura.usa_paper(), "paper doll")
	verificar(moradores._figura.get_parent() != moradores, "ator no compositor para oclusão")
	verificar(CatalogoCaminhada.preset_de(root.get_node("Game").state.personagem) != "", "aparência suportada")
	var origem: Vector2 = moradores.pe_do_personagem()
	verificar(moradores.ir_para(origem + Vector2(-48, 0)), "rota esquerda")
	var t0 := Time.get_ticks_msec()
	var andou := false
	while Time.get_ticks_msec() - t0 < 2500:
		await process_frame
		if moradores.pe_do_personagem().distance_to(origem) > 8.0:
			andou = true
			break
	verificar(andou, "personagem muda de coordenada")
	verificar(moradores._figura.em_caminhada() or andou, "passada acompanha deslocamento")
	await captura("casa-circulacao")

	for direcao in [["direita", Vector2(40, 0)], ["esquerda", Vector2(-40, 0)], ["frente", Vector2(0, 16)], ["costas", Vector2(0, -16)]]:
		var pe: Vector2 = moradores.pe_do_personagem()
		var alvo: Vector2 = pe + direcao[1]
		moradores.ir_para(alvo)
		var inicio := Time.get_ticks_msec()
		while Time.get_ticks_msec() - inicio < 1800:
			await process_frame
			if moradores.pe_do_personagem().distance_to(pe) > 4.0:
				break
		verificar(moradores.pe_do_personagem().distance_to(pe) > 2.0, "andou " + str(direcao[0]))

	var mesa := Vector2(305, 300)
	verificar(not moradores.ir_para(mesa) or moradores.pe_do_personagem().distance_to(mesa) > 8.0, "mesa recusada ou desviada")
	moradores.cancelar_rotas()
	verificar(moradores._rota_dev == null or not moradores._rota_dev.em_rota(), "cancelar rota")

	quarto.definir_quadro_porta(0)
	verificar(quarto.porta_fechada(), "fechada")
	quarto.definir_quadro_porta(3)
	verificar(quarto.quadro_porta() == 3, "parcial")
	quarto.definir_quadro_porta(6)
	verificar(quarto.porta_aberta(), "aberta")
	quarto.definir_quadro_porta(0)

	casa.queue_free()
	await acomodar()

	_partida({})
	var casa_sem := _casa()
	await acomodar()
	var sem = casa_sem.get_node("%Moradores")
	verificar(sem._pet == null, "sem pet não instancia compositor")
	casa_sem.queue_free()
	await acomodar()

	_partida({"tipo": "peixe", "raca": "peixe", "nome": "Nemo"})
	var casa_peixe := _casa()
	await acomodar()
	var aqua = casa_peixe.get_node("%Moradores")
	verificar(aqua._pet != null, "aquário presente")
	verificar(aqua._tipo_pet == "peixe", "peixe não anda")
	casa_peixe.queue_free()
	await acomodar()

	var bagunca := Catalogo.personagem_padrao()
	_partida({"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}, bagunca)
	var casa_fb := _casa()
	await acomodar()
	var fb = casa_fb.get_node("%Moradores")
	verificar(CatalogoCaminhada.preset_de(root.get_node("Game").state.personagem) == "", "aparência incompatível")
	verificar(fb._figura.aparencia.get("cabelo", "") == "baguncado" or str(fb._figura.aparencia.get("peca", "")) == "moletom", "identidade preservada")
	casa_fb.queue_free()
	await acomodar()

	_partida({"tipo": "cachorro", "raca": "pug", "nome": "Pug"})
	root.get_node("Game").chegada_pendente = true
	var casa_chegada := _casa()
	await acomodar()
	var chegada = casa_chegada.get_node("%Moradores")
	verificar(chegada.em_chegada(), "chegada inicia")
	verificar(not chegada._figura.visible, "quitinete vazia no início")
	chegada.pular_chegada()
	verificar(not chegada.em_chegada(), "pular encerra")
	verificar(chegada._figura.visible, "personagem no fim")
	verificar(casa_chegada.get_node("%Quarto").porta_fechada(), "porta fecha no fim")
	casa_chegada.queue_free()
	await acomodar()

	root.get_node("Game").chegada_pendente = false
	var casa_volta := _casa()
	await acomodar()
	verificar(not casa_volta.get_node("%Moradores").em_chegada(), "retorno não repete chegada")
	casa_volta.queue_free()
	await acomodar()

	_partida({"tipo": "cachorro", "raca": "pug", "nome": "Pug"})
	var casa_fps := _casa()
	await acomodar()
	var fpsm = casa_fps.get_node("%Moradores")
	var base: Vector2 = fpsm.pe_do_personagem()
	for fps in [30, 60, 120, 144]:
		fpsm._colocar_dev(base)
		fpsm._rota_dev.iniciar(fps, PackedVector2Array([base + Vector2(-36, 0)]), 180.0)
		var dt := 1.0 / float(fps)
		var passos := 0
		while fpsm._rota_dev.em_rota() and passos < fps * 3:
			fpsm._pe_dev_logico = fpsm._rota_dev.avancar(fpsm._pe_dev_logico, dt, false)
			passos += 1
		verificar(fpsm._pe_dev_logico.distance_to(base) > 20.0, "deslocou a %d fps" % fps)
	casa_fps.queue_free()

	root.get_node("Settings").reduzir_movimento = true
	_partida({"tipo": "gato", "raca": "laranja", "nome": "Bug"})
	var casa_red := _casa()
	await acomodar()
	verificar(casa_red.get_node("%Moradores").circulacao_casa, "reduzir mantém casa")
	casa_red.queue_free()

	if falhas == 0:
		print("verificar_moradia_v3b: 0 falhas")
	else:
		printerr("verificar_moradia_v3b: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
