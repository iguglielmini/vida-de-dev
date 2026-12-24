extends SceneTree
## Casa real: comportamentos, consumo autorizado só na captura e GIFs.
## godot --headless -s tests/verificar_pets_v2_completo.gd
## Com janela: godot -s tests/verificar_pets_v2_completo.gd -- --capturas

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
		root.get_texture().get_image().save_png("/tmp/pets-v2-completo-%s.png" % nome)


func _casa(pet: Dictionary) -> Control:
	var game: Node = root.get_node("Game")
	game.rodando = false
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
	game.rodando = false
	return casa


func _quadros(prefixo: String, n: int) -> void:
	if not OS.get_cmdline_user_args().has("--capturas") or DisplayServer.get_name() == "headless":
		return
	for i in n:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/pets-v2-completo-%s-%02d.png" % [prefixo, i])


func _quadros_lentos(prefixo: String, n: int, espera: float) -> void:
	if not OS.get_cmdline_user_args().has("--capturas") or DisplayServer.get_name() == "headless":
		return
	for i in n:
		await create_timer(espera).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/pets-v2-completo-%s-%02d.png" % [prefixo, i])


func _esperar_base(moradores: Control, limite := 40) -> void:
	for i in limite:
		if moradores._motor != null and moradores._motor.estado in ["parado", "nadar"]:
			return
		if moradores._motor != null:
			moradores._motor.atualizar(0.1, moradores._contexto())
		await process_frame


func _forcar_decisao(moradores: Control) -> void:
	for i in 8:
		moradores._motor.atualizar(0.2, moradores._contexto())
		if moradores._motor.estado not in ["parado", "nadar"]:
			return


func rodar() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false

	var vazia := _casa({})
	await acomodar()
	var sem: Control = vazia.get_node("%Moradores")
	verificar(sem._pet == null and sem._motor == null, "sem pet não instancia motor")
	await captura("sem-pet")
	vazia.queue_free()
	await acomodar()

	var casa := _casa({"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"})
	await acomodar()
	var cao: Control = casa.get_node("%Moradores")
	verificar(cao._motor != null, "motor do cão")
	verificar(cao._pet != null, "compositor único")
	cao.motor_ativo = false
	cao._motor.necessidades["atencao"] = 90.0
	NecessidadesPet.gravar(root.get_node("Game").state, cao._motor.necessidades)
	_forcar_decisao(cao)
	verificar(cao._motor.estado == "latir", "cão late por atenção")
	cao._aplicar_estado()
	await captura("caramelo-latir")
	await _quadros("caramelo-latir", 8)
	casa.queue_free()
	await acomodar()

	casa = _casa({"tipo": "gato", "raca": "laranja", "nome": "Bug"})
	await acomodar()
	var gato: Control = casa.get_node("%Moradores")
	gato.motor_ativo = false
	gato._motor.necessidades["atencao"] = 90.0
	NecessidadesPet.gravar(root.get_node("Game").state, gato._motor.necessidades)
	_forcar_decisao(gato)
	verificar(gato._motor.estado == "miar", "gato mia")
	gato._aplicar_estado()
	await captura("laranja-miar")
	await _quadros("laranja-miar", 8)
	await _esperar_base(gato)
	verificar(gato.alimentar_captura(), "captura autoriza comida")
	await captura("laranja-comer")
	await _quadros("laranja-comer", 8)
	await _esperar_base(gato)
	gato.motor_ativo = true
	gato._motor.necessidades["atencao"] = 15.0
	gato._motor._passeio = 0.0
	_forcar_decisao(gato)
	await create_timer(0.6).timeout
	await captura("laranja-passeio")
	await _quadros("laranja-andar", 10)
	casa.queue_free()
	await acomodar()

	casa = _casa({"tipo": "cachorro", "raca": "golden", "nome": "Sol"})
	await acomodar()
	var golden: Control = casa.get_node("%Moradores")
	await _esperar_base(golden)
	verificar(golden.dar_agua_captura(), "captura autoriza água")
	await captura("golden-beber")
	await _quadros("golden-beber", 8)
	await _esperar_base(golden)
	golden.reagir_cuidado()
	verificar(golden._motor.estado == "carinho", "carinho")
	await captura("golden-carinho")
	await _quadros("golden-carinho", 8)
	await _esperar_base(golden)
	golden._motor.necessidades["cansaco"] = 90.0
	golden._motor.solicitar_dormir(golden._contexto())
	golden._aplicar_estado()
	verificar(golden._motor.estado == "dormir" or golden._pet.acao_atual() == "dormir", "sono")
	await captura("golden-dormir")
	await _quadros_lentos("golden-dormir", 4, 1.1)
	golden._motor.solicitar_carinho()
	await _esperar_base(golden)
	golden._motor.necessidades["atencao"] = 15.0
	golden._motor.necessidades["cansaco"] = 10.0
	golden._motor._passeio = 0.0
	_forcar_decisao(golden)
	await create_timer(0.5).timeout
	await captura("golden-passeio")
	await _quadros("golden-andar", 10)
	verificar(golden._pe_do_pet().y >= 250.0, "chão do golden")
	var x_esq: float = golden._pe_do_pet().x
	golden._pet.definir_olhando_direita(false)
	verificar(is_equal_approx(golden._pe_do_pet().x, x_esq), "espelho não desloca")
	await captura("golden-esquerda")
	golden._pet.definir_olhando_direita(true)
	await captura("golden-direita")
	casa.queue_free()
	await acomodar()

	casa = _casa({"tipo": "gato", "raca": "frajola", "nome": "Frajola"})
	await acomodar()
	var frajola: Control = casa.get_node("%Moradores")
	var pe_f: Vector2 = frajola._pe_do_pet()
	frajola._pet.definir_olhando_direita(false)
	verificar(frajola._pe_do_pet().is_equal_approx(pe_f), "gato espelho esquerda")
	await captura("frajola-esquerda")
	frajola._pet.definir_olhando_direita(true)
	verificar(frajola._pe_do_pet().is_equal_approx(pe_f), "gato espelho direita")
	await captura("frajola-direita")
	casa.queue_free()
	await acomodar()

	casa = _casa({"tipo": "peixe", "raca": "peixe", "nome": "Nemo"})
	await acomodar()
	var peixe: Control = casa.get_node("%Moradores")
	verificar(peixe._motor.estado == "nadar", "peixe nada")
	await captura("peixe-nadar")
	await _quadros("peixe-nadar", 10)
	await _esperar_base(peixe)
	verificar(peixe.alimentar_captura(), "peixe come")
	await captura("peixe-comer")
	await _quadros("peixe-comer", 8)
	await _esperar_base(peixe)
	peixe.reagir_cuidado()
	verificar(peixe._motor.estado == "observar", "observa o aquário")
	await captura("peixe-observar")
	await _quadros("peixe-observar", 8)
	casa.queue_free()
	await acomodar()

	root.get_node("Settings").reduzir_movimento = true
	casa = _casa({"tipo": "cachorro", "raca": "pug", "nome": "Pug"})
	await acomodar()
	var pug: Control = casa.get_node("%Moradores")
	pug._motor.solicitar_dormir(pug._contexto())
	pug._aplicar_estado()
	verificar(not pug._pet.esta_tocando(), "reduzir congela sono")
	await captura("pug-reduzir-dormir")
	casa.queue_free()
	root.get_node("Settings").reduzir_movimento = false

	print("Pets V2 completo UI: %d falhas." % falhas)
	quit(1 if falhas > 0 else 0)
