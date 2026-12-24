extends SceneTree
## Capturas do laboratório do posto V1. Com janela: -- --capturas

var falhas := 0
var lab: Control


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
		root.get_texture().get_image().save_png("/tmp/posto-v1-%s.png" % nome)


func rodar() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	var cena: PackedScene = load("res://scenes/dev/character_lab.tscn")
	lab = cena.instantiate()
	root.add_child(lab)
	await acomodar()
	lab.ativar_posto(true)
	lab.escolher_preset_posto("m")
	lab.definir_digitando_posto(false)
	lab.restaurar_pintada_posto()
	await captura("lab-m")
	verificar(lab._posto != null and lab._posto.visible, "posto visível no preset M")
	verificar(lab._posto.preset_atual() == "m", "preset M")
	verificar(lab._posto.quadro_atual() == "base", "M parado")
	lab.escolher_preset_posto("f")
	await captura("lab-f")
	verificar(lab._posto.preset_atual() == "f", "preset F")
	lab.recolorir_posto("cor_roupa", Catalogo.CORES_ROUPA)
	lab.recolorir_posto("cor_cabelo", Catalogo.CORES_CABELO)
	lab.recolorir_posto("pele", Catalogo.PELES)
	lab.recolorir_posto("cor_calca", Catalogo.CORES_CALCA)
	await captura("lab-f-cor")
	lab.definir_digitando_posto(true)
	await create_timer(0.22).timeout
	await captura("lab-f-digitando")
	verificar(lab._posto.quadro_atual() == "digitar_esq", "digitação saiu da base")
	for i in 6:
		await create_timer(0.09).timeout
		await captura("seq-%d" % i)
	lab.definir_reduzir_posto(true)
	await acomodar()
	verificar(lab._posto.quadro_atual() == "base", "reduzir movimento mostra base")
	await captura("lab-f-reduzir")
	lab.visible = false
	await _sala()
	if falhas == 0:
		print("verificar_posto_v1: ok")
	quit(1 if falhas > 0 else 0)


func _sala() -> void:
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	root.get_node("SaveSystem").set_script(memoria)
	var game: Node = root.get_node("Game")
	game.state = Simulation.nova_partida({"semente": 42})
	game.state.personagem = PostoV1.aparencia_demo("m")
	game.state.emprego = {"candidatura": "posto", "empresa": "Firma da Cadeira", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1, "chefe": "tito"}
	game.state.dia = 8
	game.state.minuto = 540
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	Trabalho.preparar(game.state)
	var cena: Control = load("res://scenes/trabalho/trabalho.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()
	game.rodando = false
	verificar(cena._ambiente.mostra_posto, "sala mostra o posto quando a aparência coincide")
	verificar(not cena._computador.visible, "desktop continua fechado antes do expediente")
	await captura("sala-m")
	game.state.personagem["cabelo"] = "longo"
	cena._mostrar()
	await acomodar()
	verificar(cena._ambiente.mostra_posto, "cabelo longo usa a pose V2 na sala")
	game.state.personagem["cabelo"] = "baguncado"
	cena._mostrar()
	await acomodar()
	verificar(not cena._ambiente.mostra_posto, "cabelo sem arte volta à sala frontal")
	await captura("sala-divergente")
	game.state.personagem = PostoV1.aparencia_demo("m")
	Trabalho.agir(game.state, "iniciar")
	Trabalho.agir(game.state, "onboarding", 0)
	Trabalho.agir(game.state, "esperar_daily")
	Trabalho.agir(game.state, "entrar_daily")
	cena._mostrar()
	await acomodar()
	verificar(not cena._ambiente.mostra_posto, "daily não instala o posto")
	verificar(cena._videochamada.visible, "daily vira videochamada (Expediente V2, lote 3)")
	verificar(not cena._computador.visible, "desktop some na daily")
	await captura("sala-daily")
