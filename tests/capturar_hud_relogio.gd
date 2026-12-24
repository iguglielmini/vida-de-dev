extends SceneTree
## Capturas e quadros da HUD temporal. Rodar com janela:
##   godot -s tests/capturar_hud_relogio.gd
##   godot -s tests/capturar_hud_relogio.gd -- --escala=2

var game: Node
var casa: Control
var pasta := "res://_arquivo_local/relatorios_validacao/hud_relogio"


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 8) -> void:
	for i in n:
		await process_frame


func _escala() -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--escala="):
			return maxi(1, int(arg.get_slice("=", 1)))
	return 1


func salvar(nome: String) -> void:
	await acomodar(4)
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
	root.get_texture().get_image().save_png("%s/%s.png" % [ProjectSettings.globalize_path(pasta), nome])


func rodar() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	var escala := _escala()
	root.size = Vector2i(844 * escala, 390 * escala)
	game = root.get_node("Game")
	root.get_node("Settings").reduzir_movimento = true
	game.velocidade_id = GameClock.VELOCIDADE_NORMAL
	game.state = Simulation.nova_partida({"semente": 42})
	game.chegada_pendente = false
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	game.limpar_pausas()
	casa = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	current_scene = casa
	await acomodar()
	game.rodando = true
	await salvar("hud-%dx" % escala)
	casa.get_node("%Rapido").pressed.emit()
	await salvar("rapido-%dx" % escala)
	casa.get_node("%MuitoRapido").pressed.emit()
	await salvar("muito-rapido-%dx" % escala)
	casa._pausar()
	await salvar("pausa-%dx" % escala)
	casa._retomar_jogo()
	await salvar("retomada-%dx" % escala)
	print("capturar_hud_relogio: ok escala %d" % escala)
	quit(0)
