extends SceneTree
## Novo Jogo etapa Pet, confirmação, casa e capturas reais.
## godot --headless -s tests/verificar_pets_v2.gd
## Com janela: godot -s tests/verificar_pets_v2.gd -- --capturas

var falhas := 0
var cena: Control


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
		root.get_texture().get_image().save_png("/tmp/pets-v2-%s.png" % nome)


func _abrir_novo_jogo() -> void:
	if cena != null and is_instance_valid(cena):
		cena.queue_free()
		await acomodar()
	cena = load("res://scenes/novo_jogo/novo_jogo.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()
	cena._mostrar(1)
	await acomodar()


func _etapa() -> Control:
	return cena._etapa


func _sprite_do_cartao(card: Button) -> Texture2D:
	if card == null:
		return null
	for no in card.find_children("*", "TextureRect", true, false):
		if no.texture != null:
			return no.texture
	return card.icon


func _botao(texto: String) -> Button:
	for botao in _etapa().find_children("*", "Button", true, false):
		if botao.text == texto:
			return botao
	return null


func _clicar(texto: String) -> void:
	var botao := _botao(texto)
	if botao == null:
		verificar(false, "botão ausente: " + texto)
		return
	botao.button_pressed = true
	botao.pressed.emit()


func rodar() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = true
	CatalogoPets.limpar_cache()
	CatalogoPets.simular_ausencia_v2 = false

	await _abrir_novo_jogo()
	var etapa := _etapa()
	verificar(etapa.escolhas["pet"]["raca"] == "caramelo", "padrão caramelo")
	verificar(etapa._vitrine._pet.visible, "prévia com pet")
	verificar(etapa._vitrine._pet.texture == CatalogoPets.sprite("caramelo"), "sprite caramelo")
	verificar(Vector2i(etapa._vitrine._pet.texture.get_size()) == Vector2i(128, 112), "sprite 128x112")
	var chao: float = etapa._vitrine._figura.position.y + float(ContratoPersonagem.pes().y)
	verificar(is_equal_approx(etapa._vitrine._pet.position.y + 104.0, chao), "caramelo no chão")
	var card := _botao("Caramelo")
	var arte_cartao := _sprite_do_cartao(card)
	verificar(card != null and arte_cartao == CatalogoPets.sprite("caramelo"), "sprite do cartão")
	verificar(arte_cartao != null and Vector2i(arte_cartao.get_size()) == Vector2i(128, 112), "sprite 128x112 no cartão")
	await captura("cachorro-caramelo")

	for nome in ["Pug", "Golden", "Salsicha"]:
		_clicar(nome)
		await acomodar()
		var id := str(etapa.escolhas["pet"]["raca"])
		verificar(etapa._vitrine._pet.texture == CatalogoPets.sprite(id), "prévia " + nome)
		verificar(is_equal_approx(etapa._vitrine._pet.position.y + 104.0, chao), nome + " no chão")
		await captura("cachorro-" + id)

	_clicar("Gato")
	await acomodar()
	verificar(etapa.escolhas["pet"]["tipo"] == "gato", "trocou para gato")
	verificar(etapa.escolhas["pet"]["raca"] == "laranja", "primeira raça de gato")
	await captura("gato-laranja")
	for nome in ["Frajola", "Siamês", "Persa"]:
		_clicar(nome)
		await acomodar()
		var id := str(etapa.escolhas["pet"]["raca"])
		verificar(etapa._vitrine._pet.texture == CatalogoPets.sprite(id), "prévia " + nome)
		await captura("gato-" + id)

	_clicar("Peixe")
	await acomodar()
	verificar(etapa.escolhas["pet"]["raca"] == "peixe", "id real peixe")
	verificar(not etapa._vitrine._pet.visible, "aquário fora do chão no fallback")
	verificar(etapa._peixe_arte.texture == CatalogoPets.sprite("peixe"), "sprite peixinho no cartão")
	verificar(CatalogoPets.chave_arte("peixe") == "peixinho", "mapa peixe")
	await captura("peixe")

	etapa._campo.text = "Nemo"
	etapa._mudar_nome("Nemo")
	await acomodar()
	verificar(etapa.escolhas["pet"]["nome"] == "Nemo", "nome editável")
	verificar(etapa._vitrine._legenda.text.contains("Nemo"), "legenda com nome")

	_clicar("Gato")
	await acomodar()
	verificar(etapa.escolhas["pet"]["tipo"] == "gato", "espécie muda com pet")
	verificar(etapa.escolhas["pet"]["nome"] == "Nemo", "nome preservado na troca de espécie")

	_clicar("Sem pet")
	await acomodar()
	verificar(etapa.escolhas["pet"].is_empty(), "sem pet vazio")
	verificar(not etapa._vitrine._pet.visible, "sem textura")
	verificar(not etapa._linha_nome.visible, "nome some")
	verificar(etapa._traco.text.contains("Sem pet"), "texto sem pet")
	await captura("sem-pet")

	_clicar("Cachorro")
	await acomodar()
	verificar(etapa.escolhas["pet"]["raca"] == "caramelo", "volta ao cachorro")

	await _abrir_novo_jogo()
	verificar(_etapa().escolhas["pet"]["raca"] == "caramelo", "reabrir volta ao padrão da cena")
	verificar(_etapa()._vitrine._pet.texture == CatalogoPets.sprite("caramelo"), "reabrir mostra v2")
	await captura("reabrir")

	cena._mostrar(4)
	await acomodar()
	verificar(cena._etapa._vitrine._pet.visible, "confirmação mostra o pet")
	verificar(cena._etapa._vitrine._pet.texture == CatalogoPets.sprite("caramelo"), "confirmação usa v2")
	await captura("confirmar")

	var game: Node = root.get_node("Game")
	game.state = Simulation.nova_partida({
		"personagem": cena.escolhas["personagem"],
		"pet": {"tipo": "cachorro", "raca": "golden", "nome": "Sol"},
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
	})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await acomodar()
	var moradores: Control = casa.get_node("%Moradores")
	verificar(moradores._pet != null and moradores._pet.visible, "casa mostra o pet")
	verificar(moradores._pet.raca == "golden", "casa usa golden")
	verificar(moradores._pet.tamanho() == CatalogoPets.TAMANHO_SPRITE, "casa em tamanho nativo")
	verificar(is_equal_approx(moradores._pe_do_pet().y, moradores.canto_pet.y), "casa âncora no chão")
	await captura("casa-golden")
	casa.queue_free()
	await acomodar()

	game.state.pet = {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa_peixe: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa_peixe)
	await acomodar()
	var aqua: Control = casa_peixe.get_node("%Moradores")
	verificar(aqua._tipo_pet == "peixe", "peixe não vira outra espécie")
	verificar(aqua._pet != null and aqua._pet.raca == "peixe", "aquário v2")
	await captura("casa-peixe")
	casa_peixe.queue_free()

	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_size(Vector2i(1280, 590))
		root.size = Vector2i(1280, 590)
		await _abrir_novo_jogo()
		await captura("mobile-paisagem-cachorro")
		_clicar("Gato")
		await acomodar()
		await captura("mobile-paisagem-gato")
		_clicar("Peixe")
		await acomodar()
		await captura("mobile-paisagem-peixe")
		_clicar("Sem pet")
		await acomodar()
		await captura("mobile-paisagem-sem-pet")

	if cena != null and is_instance_valid(cena):
		cena.queue_free()
	print("Pets V2 UI: %d falhas." % falhas)
	quit(1 if falhas > 0 else 0)
