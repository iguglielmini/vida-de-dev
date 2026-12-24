extends SceneTree
## Capturas do lote V2A. Com janela: -- --capturas

const PRESETS: Array[String] = [
	"m_magro", "m_medio", "m_musculoso", "m_gordo",
	"f_magro", "f_medio", "f_musculoso", "f_gordo",
]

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
		root.get_texture().get_image().save_png("/tmp/posto-v2a-%s.png" % nome)


func captura_estacao(preset: String, nome: String, aparencia: Dictionary, digitando: bool = false) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(240, 256)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var posto := PostoTrabalho.new()
	vp.add_child(posto)
	await acomodar()
	posto.definir(aparencia, digitando)
	await acomodar()
	if digitando:
		posto.avancar(0.18)
		await acomodar()
	var imagem := Image.new()
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		imagem = vp.get_texture().get_image()
		imagem.save_png("/tmp/posto-v2a-%s.png" % nome)
	vp.queue_free()
	await acomodar()
	return imagem


func rodar() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	var cena: PackedScene = load("res://scenes/dev/character_lab.tscn")
	lab = cena.instantiate()
	root.add_child(lab)
	await acomodar()
	lab.ativar_posto(true)
	lab.escolher_preset_posto("m")
	verificar(lab._posto != null and lab._posto.visible, "V1 M continua no laboratório")
	verificar(lab._posto.preset_atual() == "m", "preset V1 M")
	lab.escolher_preset_posto("f")
	verificar(lab._posto.preset_atual() == "f", "preset V1 F")
	for preset in PRESETS:
		lab.escolher_preset_posto(preset)
		lab.definir_digitando_posto(false)
		lab.restaurar_pintada_posto()
		await captura("lab-%s" % preset)
		verificar(lab._posto.visible, "posto visível %s" % preset)
		verificar(lab._posto.preset_atual() == preset, "preset %s" % preset)
		verificar(lab._posto.quadro_atual() == "base", "parado %s" % preset)
		await captura_estacao(preset, "estacao-%s" % preset, PostoV1.aparencia_demo(preset))
	lab.escolher_preset_posto("m_medio")
	lab.recolorir_posto("cor_roupa", Catalogo.CORES_ROUPA)
	lab.recolorir_posto("cor_cabelo", Catalogo.CORES_CABELO)
	lab.recolorir_posto("pele", Catalogo.PELES)
	lab.recolorir_posto("cor_calca", Catalogo.CORES_CALCA)
	await captura("lab-m-medio-cor")
	var colorida: Dictionary = PostoV1.aparencia_demo("f_gordo")
	colorida["cores_personalizadas"] = ["pele", "cor_cabelo", "cor_roupa", "cor_calca"]
	colorida["pele"] = "5a3a24"
	colorida["cor_cabelo"] = "c9a227"
	colorida["cor_roupa"] = "e0475a"
	colorida["cor_calca"] = "34508a"
	await captura_estacao("f_gordo", "estacao-f-gordo-cor", colorida)
	lab.definir_digitando_posto(true)
	lab._posto.set_process(false)
	lab._posto.avancar(0.18)
	await captura("lab-m-medio-digitando")
	verificar(lab._posto.quadro_atual() == "digitar_esq", "digitação saiu da base")
	lab._posto.set_process(true)
	lab.definir_pausa_posto(true)
	var quadro_pausa: String = lab._posto.quadro_atual()
	await create_timer(0.40).timeout
	verificar(lab._posto.quadro_atual() == quadro_pausa, "pausa do laboratório congela")
	lab.definir_pausa_posto(false)
	lab.definir_reduzir_posto(true)
	await acomodar()
	verificar(lab._posto.quadro_atual() == "base", "reduzir movimento mostra base")
	await captura("lab-m-medio-reduzir")
	lab.definir_reduzir_posto(false)
	lab.definir_digitando_posto(false)
	await _capturar_digitacao()
	lab.visible = false
	await _sala()
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		_montar_pranchas()
	if falhas == 0:
		print("verificar_posto_v2a: ok")
	quit(1 if falhas > 0 else 0)


func _capturar_digitacao() -> void:
	if not OS.get_cmdline_user_args().has("--capturas") or DisplayServer.get_name() == "headless":
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(240, 256)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var posto := PostoTrabalho.new()
	vp.add_child(posto)
	await acomodar()
	posto.set_process(false)
	posto.definir(PostoV1.aparencia_demo("m_medio"), true)
	var passos := [0.0, 0.18, 0.12, 0.15, 0.12]
	for i in passos.size():
		if passos[i] > 0.0:
			posto.avancar(passos[i])
		await process_frame
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("/tmp/posto-v2a-digitacao-%d.png" % i)
		verificar(posto.quadro_atual() == ["base", "digitar_esq", "base", "digitar_dir", "base"][i], "quadro da digitação %d" % i)
	vp.queue_free()
	await acomodar()


func _sala() -> void:
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	root.get_node("SaveSystem").set_script(memoria)
	var game: Node = root.get_node("Game")
	game.state = Simulation.nova_partida({"semente": 42})
	game.state.personagem = PostoV1.aparencia_demo("f_musculoso")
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
	verificar(cena._ambiente.mostra_posto, "sala mostra o posto V2A quando a aparência coincide")
	verificar(not cena._computador.visible, "desktop continua fechado antes do expediente")
	await captura("sala-f-musculoso")
	game.state.personagem = PostoV1.aparencia_demo("m")
	cena._mostrar()
	await acomodar()
	verificar(cena._ambiente.mostra_posto, "sala continua mostrando o V1")
	await captura("sala-v1-m")
	game.state.personagem = PostoV1.aparencia_demo("m_magro")
	game.state.personagem["altura"] = "baixo"
	cena._mostrar()
	await acomodar()
	verificar(cena._ambiente.mostra_posto, "altura baixa usa a pose V2 na sala")
	await captura("sala-altura")
	game.state.personagem = PostoV1.aparencia_demo("f_medio")
	game.state.personagem["cabelo"] = "longo"
	cena._mostrar()
	await acomodar()
	verificar(cena._ambiente.mostra_posto, "cabelo longo usa a pose V2 na sala")
	game.state.personagem = PostoV1.aparencia_demo("m_gordo")
	game.state.personagem["oculos"] = true
	cena._mostrar()
	await acomodar()
	verificar(cena._ambiente.mostra_posto, "óculos entram no posto V2")
	game.state.personagem["cabelo"] = "baguncado"
	cena._mostrar()
	await acomodar()
	verificar(not cena._ambiente.mostra_posto, "cabelo sem arte volta à sala frontal")
	game.state.personagem = PostoV1.aparencia_demo("m_medio")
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


func _montar_pranchas() -> void:
	var prancha := Image.create_empty(960, 512, false, Image.FORMAT_RGBA8)
	prancha.fill(Color(0.08, 0.09, 0.12, 1))
	for i in PRESETS.size():
		var caminho := "/tmp/posto-v2a-estacao-%s.png" % PRESETS[i]
		if not FileAccess.file_exists(caminho):
			verificar(false, "faltou captura %s" % PRESETS[i])
			continue
		var peca := Image.new()
		if peca.load(caminho) != OK:
			verificar(false, "não leu %s" % caminho)
			continue
		var destino := Vector2i((i % 4) * 240, (i >> 2) * 256)
		prancha.blit_rect(peca, Rect2i(0, 0, peca.get_width(), peca.get_height()), destino)
	prancha.save_png("/tmp/posto-v2a-prancha.png")
	var cores := Image.create_empty(480, 256, false, Image.FORMAT_RGBA8)
	cores.fill(Color(0.08, 0.09, 0.12, 1))
	var pintada := Image.new()
	var recolorida := Image.new()
	if pintada.load("/tmp/posto-v2a-estacao-f_gordo.png") == OK:
		cores.blit_rect(pintada, Rect2i(0, 0, pintada.get_width(), pintada.get_height()), Vector2i.ZERO)
	if recolorida.load("/tmp/posto-v2a-estacao-f-gordo-cor.png") == OK:
		cores.blit_rect(recolorida, Rect2i(0, 0, recolorida.get_width(), recolorida.get_height()), Vector2i(240, 0))
	cores.save_png("/tmp/posto-v2a-prancha-cores.png")
