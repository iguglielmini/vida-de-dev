extends SceneTree
## Quadros reais da introdução: da tela de confirmação do Novo Jogo até a liberação do jogo.
## godot -s tests/capturar_introducao.gd
## Saída: _arquivo_local/relatorios_validacao/introducao/<caso>/quadro_NNNN.png
## Montar os GIFs: python3 tools/montar_gif_introducao.py
## O save do jogador é guardado antes e devolvido no fim.

const PASTA := "res://_arquivo_local/relatorios_validacao/introducao/"
const INTERVALO := 2 # grava um quadro a cada 2 do motor

var _save := PackedByteArray()
var _tinha_save := false


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 2) -> void:
	for i in n:
		await process_frame


func _gravar(caso: String, indice: int) -> void:
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path(PASTA + caso)
	DirAccess.make_dir_recursive_absolute(dir)
	root.get_texture().get_image().save_png(dir.path_join("quadro_%04d.png" % indice))


func _trocar(cena: Node) -> void:
	for filho in root.get_children():
		if filho.name in ["Game", "Settings", "SaveSystem", "UiTheme", "Transicao", "Som"]:
			continue
		filho.queue_free()
	await acomodar(4)
	root.add_child(cena)
	await acomodar(10)


func _casa() -> Control:
	for filho in root.get_children():
		if filho.find_child("Quarto", true, false) != null and filho.has_method("em_introducao"):
			return filho
	return null


func _caso(caso: String, personagem: Dictionary, pet: Dictionary) -> void:
	var game: Node = root.get_node("Game")
	game.rodando = false
	var novo: Control = load("res://scenes/novo_jogo/novo_jogo.tscn").instantiate()
	await _trocar(novo)
	current_scene = novo
	novo.escolhas["personagem"].merge(personagem, true)
	novo.escolhas["pet"] = pet
	novo._mostrar(novo.ETAPAS.size() - 1)
	await acomodar(20)
	var i := 0
	for k in 30:
		if k % INTERVALO == 0:
			await _gravar(caso, i)
			i += 1
		else:
			await process_frame
	novo.get_node("%Proximo").pressed.emit()
	var casa: Control = null
	var t0 := Time.get_ticks_msec()
	var final_em := -1
	var liberado_em := -1
	var n := 0
	while Time.get_ticks_msec() - t0 < 40000:
		if n % INTERVALO == 0:
			await _gravar(caso, i)
			i += 1
		else:
			await process_frame
		n += 1
		if casa == null:
			casa = _casa()
			continue
		if casa.em_introducao() and casa.introducao().fase() == "final" and final_em < 0:
			final_em = Time.get_ticks_msec()
		if final_em > 0 and liberado_em < 0 and Time.get_ticks_msec() - final_em > 2200:
			casa.introducao().continuar()
			liberado_em = Time.get_ticks_msec()
		if liberado_em > 0 and Time.get_ticks_msec() - liberado_em > 1600:
			break
	print("captura ", caso, ": ", i, " quadros, liberado=", liberado_em > 0, " relogio=", game.rodando)
	game.rodando = false


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("captura precisa de janela")
		quit(1)
		return
	create_timer(200).timeout.connect(func():
		printerr("captura da introdução estourou o tempo")
		_devolver()
		quit(1))
	_tinha_save = FileAccess.file_exists("user://save.json")
	if _tinha_save:
		_save = FileAccess.get_file_as_bytes("user://save.json")
	DisplayServer.window_set_size(Vector2i(844, 390))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true

	# Caminhada coberta: piloto V3A masculino com Pug.
	var piloto := CatalogoCaminhadaV3A.aparencia_piloto("m")
	piloto["nome"] = "Lia"
	await _caso("caminhada_cachorro", piloto, {"tipo": "cachorro", "raca": "pug", "nome": "Pug"})
	# Aparência do proprietário: gordo e alto, a porta não passa, entra pelo corte curto.
	var dono := {
		"nome": "Italo", "sexo": "m", "corpo": "gordo", "altura": "alto",
		"cabelo": "curto", "barba": true, "barba_estilo": "longa", "oculos": true,
		"peca": "camiseta", "cores_personalizadas": [], "pele": "f2b48a",
		"cor_cabelo": "3b2418", "cor_roupa": "e0475a", "cor_calca": "34508a",
	}
	await _caso("corte_alto_gato", dono, {"tipo": "gato", "raca": "laranja", "nome": "Bug"})
	_devolver()
	quit(0)


func _devolver() -> void:
	if _tinha_save:
		var f := FileAccess.open("user://save.json", FileAccess.WRITE)
		f.store_buffer(_save)
		f.close()
	elif FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
