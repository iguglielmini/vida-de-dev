extends SceneTree
## Captura quadros reais da animação do PopupNotificacao.
## godot -s tests/capturar_popup_notificacao.gd

var pasta := ""


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 2) -> void:
	for i in n:
		await process_frame


func salvar(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(pasta + nome)
	root.get_texture().get_image().save_png("/tmp/popup-notificacao-%s" % nome)


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("GIF precisa de janela")
		quit(1)
		return
	pasta = ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/popup_notificacao/gif_quadros/")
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
	await salvar("00-antes.png")
	cena._seguinte()
	for i in 12:
		await salvar("abrir-%02d.png" % i)
		await acomodar(1)
	await salvar("aberto.png")
	cena._popup.fechar()
	for i in 12:
		await salvar("fechar-%02d.png" % i)
		await acomodar(1)
	await salvar("fechado.png")
	root.get_node("Settings").reduzir_movimento = true
	cena._seguinte()
	await acomodar(2)
	await salvar("reduzir-aberto.png")
	cena._popup.fechar()
	await acomodar(2)
	await salvar("reduzir-fechado.png")
	print("quadros em ", pasta)
	quit(0)
