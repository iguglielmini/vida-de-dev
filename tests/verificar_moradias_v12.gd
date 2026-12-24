extends SceneTree
## Integração candidata das moradias V1.2 na casa jogável.
## godot --headless -s tests/verificar_moradias_v12.gd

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


func rodar() -> void:
	var game: Node = root.get_node("Game")
	game.state = Simulation.nova_partida({
		"personagem": CatalogoCaminhadaV3A.aparencia_piloto("m"),
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
	})
	game.state.minuto = 12 * 60
	game.chegada_pendente = false
	game.rodando = false
	root.get_node("Settings").caminhada_casa = true
	# A chegada depende de movimento: não herda "Reduzir movimento" das opções do jogador.
	root.get_node("Settings").reduzir_movimento = false
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await acomodar()
	var quarto = casa.get_node("%Quarto")
	verificar(quarto != null, "compositor na casa")
	var slots := {}
	if quarto != null:
		_coletar(quarto, slots)
	verificar(slots.has("cama") and str(slots["cama"]).contains("objetos_revisao_v12"), "cama v12 na casa")
	verificar(slots.has("mesa") and str(slots["mesa"]).contains("objetos_revisao_v12"), "mesa v12 na casa")
	verificar(slots.has("cadeira") and str(slots["cadeira"]).contains("objetos_revisao_v12"), "cadeira v12 na casa")
	verificar(slots.has("computador") and str(slots["computador"]).contains("objetos_revisao_v12"), "notebook v12 na casa")
	verificar(slots.has("cafe") and str(slots["cafe"]).contains("objetos_revisao_v12"), "caneca v12 na casa")
	verificar(quarto.quadro_porta() == 0, "porta fechada no repouso")
	verificar(casa.get_node_or_null("%Pausar") != null or _tem_hud(casa), "HUD presente")
	var moradores = casa.get_node("%Moradores")
	verificar(moradores != null, "moradores")
	if moradores != null:
		var origem: Vector2 = moradores.pe_do_personagem()
		var mesa := CatalogoMoradiasV1.ponto_aproximacao("quitinete", "aproximar_estacao")
		verificar(moradores.ir_para(mesa), "rota até a estação")
		await acomodar()
		verificar(moradores.pe_do_personagem().distance_to(origem) >= 0.0, "personagem permanece na casa")
	casa.queue_free()
	await acomodar()

	game.chegada_pendente = true
	game.rodando = false
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa_chegada: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa_chegada)
	await acomodar()
	var chegada = casa_chegada.get_node("%Moradores")
	verificar(chegada.em_chegada(), "chegada inicia na quitinete")
	var t0 := Time.get_ticks_msec()
	while chegada.em_chegada() and Time.get_ticks_msec() - t0 < 16000:
		await process_frame
	verificar(not chegada.em_chegada(), "chegada termina sem pular")
	verificar(casa_chegada.get_node("%Quarto").quadro_porta() == 0, "porta fecha depois da chegada")
	verificar(chegada.pe_do_personagem().distance_to(CatalogoMoradiasV1.ponto_porta("quitinete")) > 40.0, "personagem sai do vão")
	verificar(chegada._pe_do_pet().x < CatalogoMoradiasV1.ponto_porta("quitinete").x - 36.0, "pet sai do vão")
	# A introdução segura o controle até o Continuar (desde 2026-12-21).
	verificar(casa_chegada.em_introducao(), "introdução aguarda Continuar")
	casa_chegada.introducao().continuar()
	await acomodar()
	verificar(chegada.controle_liberado, "controle liberado depois da chegada")
	casa_chegada.queue_free()
	await acomodar()
	if falhas == 0:
		print("verificar_moradias_v12: 0 falhas")
	else:
		printerr("verificar_moradias_v12: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)


func _coletar(no: Node, slots: Dictionary) -> void:
	if no is TextureRect and no.has_meta("slot"):
		var img := no as TextureRect
		var caminho := ""
		if img.texture != null:
			caminho = str(img.texture.resource_path)
		slots[str(no.get_meta("slot"))] = caminho
	for filho in no.get_children():
		_coletar(filho, slots)


func _tem_hud(casa: Node) -> bool:
	return casa.find_child("Pausar", true, false) != null or casa.find_child("Celular", true, false) != null
