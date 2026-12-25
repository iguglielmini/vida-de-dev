extends SceneTree
## QA visual da moradia V1.2: partida real do menu até a quitinete.
## godot -s tests/qa_moradias_v12.gd

var pasta := ""
var falhas := 0
var notas: PackedStringArray = []


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 8) -> void:
	for i in n:
		await process_frame


func salvar(nome: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(pasta + nome)


func registrar(ok: bool, texto: String) -> void:
	if ok:
		notas.append("OK  " + texto)
		print("OK  ", texto)
	else:
		falhas += 1
		notas.append("FALHA  " + texto)
		printerr("FALHA  ", texto)


func _achar_lineedit(no: Node) -> LineEdit:
	if no is LineEdit:
		return no
	for filho in no.get_children():
		var achado := _achar_lineedit(filho)
		if achado != null:
			return achado
	return null


func _trocar(cena: Node) -> void:
	for filho in root.get_children():
		if filho.name in ["Game", "Settings", "SaveSystem", "UiTheme", "Transicao"]:
			continue
		filho.queue_free()
	await acomodar(4)
	root.add_child(cena)
	await acomodar(10)


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("QA precisa de janela")
		quit(1)
		return
	create_timer(180).timeout.connect(func():
		printerr("QA v12 estourou o tempo")
		quit(1)
	)
	pasta = ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/moradias_v12/qa/")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.size = Vector2i(1688, 780)
	DisplayServer.window_set_size(Vector2i(1688, 780))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	var settings: Node = root.get_node("Settings")
	settings.reduzir_movimento = false
	settings.caminhada_casa = true
	var game: Node = root.get_node("Game")
	game.rodando = false

	var menu: Control = load("res://scenes/menu/tela_inicial.tscn").instantiate()
	await _trocar(menu)
	current_scene = menu
	await salvar("01-menu.png")
	registrar(menu.get_node_or_null("Palco/NovoJogo") != null, "menu inicial abriu")
	var novo_btn: Button = menu.get_node("Palco/NovoJogo")
	novo_btn.pressed.emit()
	await acomodar(12)
	if root.get_node("SaveSystem").tem_save():
		novo_btn.pressed.emit()
	await acomodar(40)
	await salvar("02-novo-jogo-personagem.png")

	var novo: Control = null
	for filho in root.get_children():
		if filho.get_script() != null and str(filho.get_script().resource_path).ends_with("novo_jogo.gd"):
			novo = filho
	if novo == null:
		# Transicao pode ter trocado a cena atual.
		for filho in root.get_children():
			if filho.name == "NovoJogo" or filho.find_child("Proximo", true, false) != null:
				novo = filho
	registrar(novo != null, "novo jogo abriu a partir do menu")
	if novo == null:
		_encerrar()
		return

	var campo := _achar_lineedit(novo)
	registrar(campo != null, "campo de nome do dev")
	if campo != null:
		campo.text = "Lia"
		campo.text_changed.emit("Lia")
	novo.escolhas["personagem"]["nome"] = "Lia"
	novo.escolhas["personagem"]["cabelo"] = "curto"
	novo.escolhas["personagem"]["peca"] = "camiseta"
	novo.escolhas["personagem"]["sexo"] = "m"
	novo.escolhas["personagem"]["corpo"] = "medio"
	novo.escolhas["personagem"]["altura"] = "medio"
	novo.get_node("%Proximo").pressed.emit()
	await acomodar(10)
	await salvar("03-novo-jogo-pet.png")
	novo.escolhas["pet"] = {"tipo": "cachorro", "raca": "pug", "nome": "Pug"}
	var campo_pet := _achar_lineedit(novo)
	if campo_pet != null:
		campo_pet.text = "Pug"
		campo_pet.text_changed.emit("Pug")
	novo.get_node("%Proximo").pressed.emit()
	await acomodar(6)
	await salvar("04-novo-jogo-origem.png")
	novo.get_node("%Proximo").pressed.emit()
	await acomodar(6)
	await salvar("05-novo-jogo-regiao.png")
	novo.get_node("%Proximo").pressed.emit()
	await acomodar(6)
	await salvar("06-novo-jogo-confirmar.png")
	novo.get_node("%Proximo").pressed.emit()
	await acomodar(40)
	await salvar("07-introducao.png")

	# Desde 2026-12-21 a introdução roda na própria quitinete: não há cena de mudança no meio.
	var casa: Control = null
	for filho in root.get_children():
		if filho.find_child("Quarto", true, false) != null:
			casa = filho
	registrar(casa != null, "quitinete jogável abriu direto")
	if casa == null:
		_encerrar()
		return
	registrar(casa.em_introducao(), "introdução na quitinete")
	await salvar("08-chegada-ou-casa.png")

	var moradores = casa.get_node("%Moradores")
	var quarto = casa.get_node("%Quarto")
	var t0 := Time.get_ticks_msec()
	while moradores.em_chegada() and Time.get_ticks_msec() - t0 < 22000:
		await process_frame
	await salvar("09-casa-apos-chegada.png")
	registrar(not moradores.em_chegada(), "chegada terminou")
	registrar(casa.em_introducao() and casa.introducao().continuar_visivel(), "Continuar no fim da introdução")
	if casa.em_introducao():
		casa.introducao().continuar()
	await acomodar(30)
	registrar(not casa.em_introducao() and game.rodando, "jogo liberado após Continuar")
	registrar(quarto.quadro_porta() == 0, "porta fechada depois da chegada")
	registrar(moradores.pe_do_personagem().distance_to(CatalogoMoradiasV1.ponto_porta("quitinete")) > 40.0, "personagem saiu do vão")
	registrar(moradores._pe_do_pet().x < CatalogoMoradiasV1.ponto_porta("quitinete").x - 36.0, "pet saiu do vão")
	registrar(moradores.controle_liberado, "controle liberado depois da chegada")
	registrar(str(game.state.personagem.get("nome", "")) == "Lia" or str(game.state.personagem.get("cabelo", "")) == "curto", "identidade da criação preservada")
	registrar(int(game.state.saldo) > 0, "saldo inicial presente")
	registrar(GameState.SCHEMA_VERSION == 16, "schema 16 (estudos do DevLab, ADR 0019)")
	registrar(not game.state.to_dict().has("mobilia"), "save sem campo de mobília")

	# Períodos
	for par in [["manha", 7 * 60 + 30], ["dia", 12 * 60], ["tarde", 17 * 60 + 30], ["noite", 21 * 60]]:
		game.state.minuto = int(par[1])
		game.rodando = false
		if casa.has_method("_atualizar"):
			casa._atualizar(game.state)
		else:
			quarto.aplicar_estado(game.state)
		await acomodar(8)
		await salvar("10-periodo-%s.png" % par[0])
		registrar(quarto.periodo_atual() == str(par[0]), "período " + str(par[0]))
		registrar(casa.get_node("%Hora").text == GameClock.formatar_hora(int(par[1])), "relógio " + str(par[0]))

	# Porta
	game.state.minuto = 12 * 60
	if casa.has_method("_atualizar"):
		casa._atualizar(game.state)
	else:
		quarto.aplicar_estado(game.state)
	await acomodar(4)
	for q in 7:
		quarto.definir_quadro_porta(q)
		moradores._definir_porta(q)
		await acomodar(3)
		await salvar("11-porta-%02d.png" % q)
	for q in range(6, -1, -1):
		quarto.definir_quadro_porta(q)
		moradores._definir_porta(q)
		await acomodar(3)
	await salvar("12-porta-fechada.png")
	registrar(quarto.quadro_porta() == 0, "porta voltou a fechar")

	# Circulação
	var origem: Vector2 = moradores.pe_do_personagem()
	var pet0: Vector2 = moradores._pe_pet_logico
	moradores.ir_para(CatalogoMoradiasV1.ponto_aproximacao("quitinete", "aproximar_estacao"))
	await acomodar(50)
	await salvar("13-anda-estacao.png")
	var meio: Vector2 = moradores.pe_do_personagem()
	registrar(meio.distance_to(origem) > 24.0, "personagem mudou de coordenada")
	registrar(meio.distance_to(CatalogoMoradiasV1.ponto_aproximacao("quitinete", "aproximar_estacao")) < 28.0, "personagem chegou perto da estação")
	moradores.ir_para(CatalogoMoradiasV1.ponto_aproximacao("quitinete", "dormir"))
	await acomodar(50)
	await salvar("14-anda-cama.png")
	await acomodar(40)
	await salvar("15-pet-depois.png")
	var pet1: Vector2 = moradores._pe_pet_logico
	registrar(pet1.distance_to(pet0) > 8.0, "pet se deslocou")
	registrar(pet1.x < CatalogoMoradiasV1.ponto_porta("quitinete").x - 36.0, "pet permanece fora do vão")

	# Obstáculo: destino na mesa deve ser recusado ou desviado
	var pegada_mesa: Array = [0, 0, 0, 0]
	for peca in CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial()):
		if str(peca.get("slot", "")) == "mesa":
			pegada_mesa = peca.get("pegada", pegada_mesa)
	var mesa_bloqueada := CatalogoMoradiasV1.retangulo_fonte_para_palco(pegada_mesa)
	var antes: Vector2 = moradores.pe_do_personagem()
	moradores.ir_para(mesa_bloqueada.get_center())
	await acomodar(20)
	await salvar("16-colisao-mesa.png")
	registrar(moradores.pe_do_personagem().distance_to(mesa_bloqueada.get_center()) > 6.0, "personagem não parou no centro da mesa")

	# Piscar / respirar
	var figura = moradores._figura
	moradores.cancelar_rotas()
	await acomodar(20)
	figura.disparar_piscar()
	await acomodar(1)
	await salvar("17-piscar.png")
	await acomodar(90)
	await salvar("18-respiracao.png")
	registrar(figura.has_method("disparar_piscar"), "figura expõe piscar")
	registrar(moradores.pe_do_personagem().y < 350.0, "pés do personagem acima do HUD")

	# Pausa
	casa.get_node("%Pausar").pressed.emit()
	await acomodar(6)
	await salvar("19-pausa.png")
	registrar(casa.get_node("%Pausa").visible, "pausa abriu")
	casa.get_node("%Retomar").pressed.emit()
	await acomodar(4)

	# Reduzir movimento
	settings.reduzir_movimento = true
	settings.mudou.emit()
	await acomodar(8)
	await salvar("20-reduzir-movimento.png")
	settings.reduzir_movimento = false
	settings.mudou.emit()

	# Resoluções
	for tam in [Vector2i(844, 390), Vector2i(1280, 720), Vector2i(1688, 780)]:
		DisplayServer.window_set_size(tam)
		root.size = tam
		await acomodar(8)
		await salvar("21-resolucao-%dx%d.png" % [tam.x, tam.y])
		registrar(root.get_texture().get_image().get_width() > 0, "captura %dx%d" % [tam.x, tam.y])

	# Posto V2 no laboratório
	var lab: Control = load("res://scenes/dev/character_lab.tscn").instantiate()
	await _trocar(lab)
	await acomodar(8)
	if lab.has_method("_alternar_posto"):
		lab._alternar_posto(true)
	await acomodar(8)
	await salvar("22-posto-v2-lab.png")
	registrar(lab.get("_posto") != null, "laboratório montou o posto")

	_encerrar()


func _encerrar() -> void:
	var arq := FileAccess.open(pasta + "relatorio-qa.txt", FileAccess.WRITE)
	if arq != null:
		arq.store_string("\n".join(notas) + "\nfalhas=%d\n" % falhas)
		arq.close()
	print("QA v12 falhas=", falhas, " em ", pasta)
	quit(0 if falhas == 0 else 1)
