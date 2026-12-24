extends SceneTree
## Casa real: espécies, ações, passeio, cuidado e capturas.
## godot --headless -s tests/verificar_pets_v2_anim.gd
## Com janela: godot -s tests/verificar_pets_v2_anim.gd -- --capturas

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
		root.get_texture().get_image().save_png("/tmp/pets-v2-anim-%s.png" % nome)


func _casa(pet: Dictionary) -> Control:
	var game: Node = root.get_node("Game")
	game.state = Simulation.nova_partida({
		"personagem": {"nome": "Dev", "sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto", "peca": "camiseta"},
		"pet": pet,
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
	})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	return casa


func rodar() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false
	CatalogoPets.limpar_cache()
	CatalogoPets.simular_ausencia_anim = false
	CatalogoPets.simular_ausencia_v2 = false

	var casa_vazia := _casa({})
	await acomodar()
	var vazios: Control = casa_vazia.get_node("%Moradores")
	verificar(vazios._pet == null, "sem pet não instancia compositor")
	await captura("sem-pet")
	casa_vazia.queue_free()
	await acomodar()

	var racas := [
		{"tipo": "cachorro", "raca": "caramelo", "acoes": ["parado", "andar", "latir", "comer", "beber", "carinho"]},
		{"tipo": "cachorro", "raca": "pug", "acoes": ["parado", "andar", "latir", "comer", "beber", "carinho"]},
		{"tipo": "cachorro", "raca": "golden", "acoes": ["parado", "andar", "latir", "comer", "beber", "carinho"]},
		{"tipo": "cachorro", "raca": "salsicha", "acoes": ["parado", "andar", "latir", "comer", "beber", "carinho"]},
		{"tipo": "gato", "raca": "laranja", "acoes": ["parado", "andar", "miar", "comer", "beber", "carinho"]},
		{"tipo": "gato", "raca": "frajola", "acoes": ["parado", "andar", "miar", "comer", "beber", "carinho"]},
		{"tipo": "gato", "raca": "siames", "acoes": ["parado", "andar", "miar", "comer", "beber", "carinho"]},
		{"tipo": "gato", "raca": "persa", "acoes": ["parado", "andar", "miar", "comer", "beber", "carinho"]},
		{"tipo": "peixe", "raca": "peixe", "acoes": ["parado", "nadar", "comer", "observar"]},
	]
	for item in racas:
		var casa := _casa({"tipo": item["tipo"], "raca": item["raca"], "nome": "Pet"})
		await acomodar()
		var moradores: Control = casa.get_node("%Moradores")
		moradores.motor_ativo = false
		if moradores._motor != null:
			moradores._motor.pausar(true)
		verificar(moradores._pet != null, "compositor " + item["raca"])
		verificar(not moradores._pet.usa_fallback(), "animação " + item["raca"])
		verificar(is_equal_approx(moradores._pe_do_pet().y, moradores.canto_pet.y), "chão " + item["raca"])
		verificar(is_equal_approx(moradores._pe_do_pet().x, moradores.canto_pet.x), "canto " + item["raca"])
		verificar(moradores._pet.position.is_equal_approx(moradores.canto_pet - CatalogoPets.ANCORA), "âncora " + item["raca"])
		if item["tipo"] == "peixe":
			verificar(moradores._pet.acao_atual() == "nadar", "peixe nada")
		for acao in item["acoes"]:
			verificar(moradores._pet.tocar(acao), "%s %s" % [item["raca"], acao])
			if acao in ["comer", "beber"] and item["tipo"] != "peixe":
				verificar(moradores._pet.tem_pote_incorporado(), "pote único " + item["raca"])
			if acao in ["latir", "miar"]:
				var esperou := 0
				while moradores._pet.quadro_atual() != 1 and esperou < 20:
					await process_frame
					esperou += 1
				verificar(moradores._pet.quadro_atual() == 1, "boca aberta " + item["raca"])
			await captura("%s-%s" % [item["raca"], acao])
		if item["tipo"] != "peixe":
			moradores._pet.definir_olhando_direita(false)
			moradores._pet.tocar("andar")
			await captura("%s-andar-esquerda" % item["raca"])
			moradores._andando = true
			moradores._colocar_pet(moradores._pe_do_pet() + Vector2(40, 0))
			moradores._pet.definir_olhando_direita(true)
			await create_timer(0.25).timeout
			verificar(moradores._pet.acao_atual() == "andar" or moradores._andando, "passeio " + item["raca"])
			await captura("%s-passeio" % item["raca"])
		casa.queue_free()
		await acomodar()

	var casa_cao := _casa({"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"})
	await acomodar()
	var cao: Control = casa_cao.get_node("%Moradores")
	cao.motor_ativo = false
	verificar(cao._pet.tocar("latir"), "latido one-shot")
	await create_timer(0.6).timeout
	verificar(cao._pet.acao_atual() == "parado", "latido volta a parado")
	var game: Node = root.get_node("Game")
	verificar(game.cuidar_saude("pet"), "cuidado existente")
	await acomodar()
	verificar(cao._pet.acao_atual() == "carinho", "cuidado dispara carinho")
	await captura("caramelo-cuidado")
	casa_cao.queue_free()
	await acomodar()

	var casa_peixe := _casa({"tipo": "peixe", "raca": "peixe", "nome": "Nemo"})
	await acomodar()
	verificar(game.cuidar_saude("pet"), "observar aquário")
	await acomodar()
	var aqua: Control = casa_peixe.get_node("%Moradores")
	aqua.motor_ativo = false
	verificar(aqua._pet.acao_atual() == "observar", "cuidado observa o peixe")
	await captura("peixe-cuidado")
	casa_peixe.queue_free()
	await acomodar()

	root.get_node("Settings").reduzir_movimento = true
	var casa_red := _casa({"tipo": "gato", "raca": "laranja", "nome": "Bug"})
	await acomodar()
	var gato: Control = casa_red.get_node("%Moradores")
	gato.motor_ativo = false
	verificar(gato._pet.tocar("miar"), "miar reduzido")
	verificar(not gato._pet.esta_tocando(), "reduzir suspende avanço")
	verificar(gato._pet.quadro_atual() == 1, "pose significativa")
	await captura("laranja-reduzir")
	casa_red.queue_free()
	await acomodar()
	root.get_node("Settings").reduzir_movimento = false

	var casa_pausa := _casa({"tipo": "cachorro", "raca": "golden", "nome": "Sol"})
	await acomodar()
	var golden: Control = casa_pausa.get_node("%Moradores")
	golden.motor_ativo = false
	golden._pet.tocar("andar")
	paused = true
	await acomodar()
	var quadro: int = golden._pet.quadro_atual()
	await create_timer(0.3).timeout
	verificar(golden._pet.quadro_atual() == quadro, "pausa congela")
	paused = false
	casa_pausa.queue_free()
	await acomodar()

	CatalogoPets.simular_ausencia_anim = true
	CatalogoPets.limpar_cache()
	var casa_fb := _casa({"tipo": "cachorro", "raca": "pug", "nome": "Pug"})
	await acomodar()
	var fb: Control = casa_fb.get_node("%Moradores")
	fb.motor_ativo = false
	verificar(fb._pet.usa_fallback(), "fallback estático na casa")
	await captura("pug-fallback")
	casa_fb.queue_free()
	CatalogoPets.simular_ausencia_anim = false
	CatalogoPets.limpar_cache()

	print("Pets V2 anim UI: %d falhas." % falhas)
	quit(1 if falhas > 0 else 0)
