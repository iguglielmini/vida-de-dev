extends SceneTree
## Captura quadros reais para GIFs do Novo Jogo V2.1.
## godot -s tests/capturar_novo_jogo_v2_gifs.gd

var pasta := ""


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 2) -> void:
	for i in n:
		await process_frame


func salvar(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(pasta + nome)


func _piloto(cena: Control) -> void:
	cena.escolhas["personagem"]["nome"] = "Lia"
	cena.escolhas["personagem"]["sexo"] = "m"
	cena.escolhas["personagem"]["corpo"] = "musculoso"
	cena.escolhas["personagem"]["altura"] = "alto"
	cena.escolhas["personagem"]["peca"] = "moletom"
	cena.escolhas["personagem"]["cabelo"] = "curto"
	cena.escolhas["personagem"]["barba"] = true
	cena.escolhas["personagem"]["barba_estilo"] = "longa"
	cena.escolhas["personagem"]["oculos"] = false
	cena.escolhas["personagem"]["cores_personalizadas"] = []


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("GIF precisa de janela")
		quit(1)
		return
	pasta = ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/novo_jogo_v21/gif_quadros/")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	memoria.reload()
	root.get_node("SaveSystem").set_script(memoria)
	var cena: Control = load("res://scenes/novo_jogo/novo_jogo.tscn").instantiate()
	root.add_child(cena)
	await acomodar(8)
	_piloto(cena)
	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}
	cena._mostrar(1)
	await acomodar(4)
	for i in 12:
		await acomodar(3)
		await salvar("pug-%02d.png" % i)
	cena.escolhas["pet"] = {"tipo": "gato", "raca": "laranja", "nome": "Bug"}
	cena._mostrar(1)
	await acomodar(4)
	for i in 12:
		await acomodar(3)
		await salvar("gato-%02d.png" % i)
	cena.escolhas["pet"] = {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}
	cena._mostrar(1)
	await acomodar(4)
	for i in 12:
		await acomodar(3)
		await salvar("peixe-%02d.png" % i)
	cena.escolhas["personagem"]["altura"] = "alto"
	cena.escolhas["personagem"]["cabelo"] = "longo"
	cena.escolhas["pet"] = {}
	cena._mostrar(0)
	await acomodar(4)
	await salvar("alto-longo.png")
	cena._mostrar(0)
	await acomodar(4)
	for i in 8:
		await acomodar(4)
		await salvar("ambiente-%02d.png" % i)
	root.get_node("Settings").reduzir_movimento = true
	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}
	_piloto(cena)
	cena._mostrar(1)
	await acomodar(6)
	await salvar("reduzir.png")
	print("quadros em ", pasta)
	quit(0)
