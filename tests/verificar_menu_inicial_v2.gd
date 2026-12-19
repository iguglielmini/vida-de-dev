extends SceneTree
## Menu inicial real: save, foco, relógios, pausa e capturas com janela.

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
		root.get_texture().get_image().save_png("/tmp/menu-inicial-v2-%s.png" % nome)


func _abrir() -> void:
	if cena != null and is_instance_valid(cena):
		cena.queue_free()
		await acomodar()
	cena = load("res://scenes/menu/tela_inicial.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()


func rodar() -> void:
	create_timer(50).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false

	var memoria := GDScript.new()
	memoria.source_code = """
extends Node
var _tem := false
var _dados := {}
func tem_save() -> bool:
	return _tem
func ler() -> Dictionary:
	return _dados
func escrever(_d: Dictionary) -> Error:
	return OK
func apagar() -> void:
	_tem = false
	_dados = {}
"""
	verificar(memoria.reload() == OK, "save isolado")
	var save: Node = root.get_node("SaveSystem")
	save.set_script(memoria)

	save._tem = false
	save._dados = {}
	await _abrir()
	verificar(not cena.get_node("%Continuar").visible, "sem save esconde Continuar")
	verificar(cena.get_node("%NovoJogo").has_focus(), "sem save foca Novo jogo")
	verificar(cena.get_node("%Arte").quantidade_camadas() == 7, "sete camadas na cena")
	verificar(cena.get_node("%Arte").texturas_carregadas(), "recursos da cena")
	verificar(not str(cena.get_node("%InfoSave").text).contains("06 jan 2024"), "sem valor fictício")
	await captura("sem-save")

	var estado := Simulation.nova_partida({"semente": 7, "personagem": {"nome": "Lia"}})
	save._tem = true
	save._dados = estado.to_dict()
	await _abrir()
	verificar(cena.get_node("%Continuar").visible, "com save mostra Continuar")
	verificar(cena.get_node("%Continuar").has_focus(), "com save foca Continuar")
	var resumo: String = cena.get_node("%InfoSave").text
	verificar(resumo.contains("Lia"), "resumo usa o nome real")
	verificar(resumo != "Dev · 06 jan 2024 · R$ 1.500", "resumo não usa a prévia")
	verificar(cena.get_node("%Versao").text.begins_with("v"), "versão dinâmica")
	await captura("com-save")
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_size(Vector2i(1280, 720))
		root.size = Vector2i(1280, 720)
		await acomodar()
		await captura("mobile-1280x720")
		DisplayServer.window_set_size(Vector2i(1688, 780))
		root.size = Vector2i(844, 390)
		await acomodar()

	cena.get_node("%Opcoes").grab_focus()
	await acomodar()
	verificar(cena.get_node("%Opcoes").has_focus(), "foco em Opções")
	verificar(str(cena.get_node("%Opcoes").text).begins_with("▶"), "seta na opção focada")
	await captura("opcoes")

	cena.get_node("%NovoJogo").grab_focus()
	await acomodar()
	await captura("novo-jogo")

	var arte: MenuInicialArte = cena.get_node("%Arte")
	arte.set_process(false)
	arte.reiniciar()
	arte.avancar_ms(180)
	verificar(arte.quadro_atual("dev") == 1, "dev avançou")
	verificar(arte.quadro_atual("gato_rabo") == 0, "rabo independente")
	arte.avancar_ms(390)
	verificar(arte.quadro_atual("dev") == 0, "wrap do dev")
	arte.notification(Node.NOTIFICATION_PAUSED)
	var quadro_pausa := arte.quadro_atual("cafe_fumaca")
	arte.avancar_ms(500)
	verificar(arte.quadro_atual("cafe_fumaca") == quadro_pausa, "pausa congela fumaça")
	arte.notification(Node.NOTIFICATION_UNPAUSED)

	root.get_node("Settings").reduzir_movimento = true
	arte.atualizar_movimento()
	arte.avancar_ms(9999)
	verificar(arte.quadro_atual("dev") == 0, "reduzir: dev")
	verificar(arte.quadro_atual("gato_rabo") == 0, "reduzir: rabo")
	verificar(arte.quadro_atual("cafe_fumaca") == 0, "reduzir: fumaça")
	await captura("reduzir-movimento")
	root.get_node("Settings").reduzir_movimento = false
	arte.atualizar_movimento()
	arte.set_process(false)

	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		for i in 12:
			arte.avancar_ms(140)
			await captura("loop-%02d" % i)
		DisplayServer.window_set_size(Vector2i(1688, 780))
		root.size = Vector2i(844, 390)

	cena.queue_free()
	await acomodar()
	verificar(not is_instance_valid(cena) or not cena.is_inside_tree(), "saiu da árvore")

	print("Menu inicial V2: ", falhas, " falhas")
	quit(1 if falhas > 0 else 0)
