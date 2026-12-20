extends SceneTree
## Capturas e quadros reais do palco do Novo Jogo.
## godot -s tests/capturar_palco_novo_jogo.gd

var pasta := ""


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 2) -> void:
	for i in n:
		await process_frame


func esperar(ms: int) -> void:
	await create_timer(float(ms) / 1000.0).timeout
	await process_frame


func salvar(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(pasta + nome)
	root.get_texture().get_image().save_png("/tmp/palco-novo-jogo-%s" % nome)


func _base(cena: Control) -> void:
	cena.escolhas["personagem"]["nome"] = "Lia"
	cena.escolhas["personagem"]["sexo"] = "m"
	cena.escolhas["personagem"]["corpo"] = "medio"
	cena.escolhas["personagem"]["altura"] = "medio"
	cena.escolhas["personagem"]["peca"] = "camiseta"
	cena.escolhas["personagem"]["cabelo"] = "curto"
	cena.escolhas["personagem"]["barba"] = false
	cena.escolhas["personagem"]["barba_estilo"] = "nenhuma"
	cena.escolhas["personagem"]["oculos"] = false
	cena.escolhas["personagem"]["cores_personalizadas"] = []


func _piloto(cena: Control) -> void:
	_base(cena)
	cena.escolhas["personagem"]["corpo"] = "musculoso"
	cena.escolhas["personagem"]["altura"] = "alto"
	cena.escolhas["personagem"]["peca"] = "moletom"
	cena.escolhas["personagem"]["barba"] = true
	cena.escolhas["personagem"]["barba_estilo"] = "longa"


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("captura precisa de janela")
		quit(1)
		return
	pasta = ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/palco_novo_jogo/")
	DirAccess.make_dir_recursive_absolute(pasta)
	DirAccess.make_dir_recursive_absolute(pasta + "gif_quadros/")
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	memoria.reload()
	root.get_node("SaveSystem").set_script(memoria)
	var cena: Control = load("res://scenes/novo_jogo/novo_jogo.tscn").instantiate()
	root.add_child(cena)
	await acomodar(8)

	_base(cena)
	cena.escolhas["pet"] = {}
	cena._mostrar(0)
	await acomodar(6)
	await salvar("01-sem-pet.png")

	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}
	cena._mostrar(1)
	await acomodar(6)
	await salvar("02-par-caramelo.png")

	_piloto(cena)
	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}
	cena._mostrar(1)
	await acomodar(6)
	await salvar("03-piloto-pug.png")

	cena.escolhas["pet"] = {"tipo": "gato", "raca": "laranja", "nome": "Bug"}
	cena._mostrar(1)
	await acomodar(6)
	await salvar("04-piloto-laranja.png")

	cena.escolhas["pet"] = {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}
	cena._mostrar(1)
	await acomodar(6)
	await salvar("05-piloto-peixe.png")

	_base(cena)
	cena.escolhas["personagem"]["altura"] = "alto"
	cena.escolhas["personagem"]["cabelo"] = "longo"
	cena.escolhas["personagem"]["corpo"] = "gordo"
	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "golden", "nome": "Sol"}
	cena._mostrar(1)
	await acomodar(6)
	await salvar("06-gordo-alto-golden.png")

	_base(cena)
	cena.escolhas["personagem"]["sexo"] = "f"
	cena.escolhas["personagem"]["cabelo"] = "cacheado"
	cena.escolhas["personagem"]["oculos"] = true
	cena.escolhas["personagem"]["cores_personalizadas"] = ["cabelo", "roupa"]
	cena.escolhas["personagem"]["cor_cabelo"] = "c0652a"
	cena.escolhas["personagem"]["cor_roupa"] = "3f8fd6"
	cena.escolhas["pet"] = {"tipo": "gato", "raca": "persa", "nome": "Lua"}
	cena._mostrar(1)
	await acomodar(6)
	await salvar("07-recolor-persa.png")

	root.get_node("Settings").reduzir_movimento = true
	_base(cena)
	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}
	cena._mostrar(1)
	await acomodar(6)
	await salvar("08-reduzir-movimento.png")
	root.get_node("Settings").reduzir_movimento = false

	_base(cena)
	cena.escolhas["pet"] = {}
	cena._mostrar(0)
	await acomodar(4)
	for i in 12:
		await esperar(180)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(pasta + "gif_quadros/fumaca-%02d.png" % i)

	_base(cena)
	cena.escolhas["pet"] = {}
	cena._mostrar(0)
	await acomodar(4)
	for i in 12:
		await esperar(350)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(pasta + "gif_quadros/respiracao-%02d.png" % i)

	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}
	cena._mostrar(1)
	await acomodar(4)
	for i in 12:
		await esperar(160)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(pasta + "gif_quadros/pet-%02d.png" % i)

	root.size = Vector2i(1280, 720)
	await acomodar(6)
	await salvar("09-proporcao-1280x720.png")
	root.size = Vector2i(1024, 768)
	await acomodar(6)
	await salvar("10-proporcao-1024x768.png")
	root.size = Vector2i(844, 390)
	await acomodar(4)
	await salvar("11-proporcao-844x390.png")
	quit(0)
