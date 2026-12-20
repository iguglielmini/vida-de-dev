extends SceneTree
## Fluxo Novo Jogo V2: nomes, etapas, fallback, animação e capturas.
## godot --headless -s tests/verificar_novo_jogo_v2.gd
## Com janela: godot -s tests/verificar_novo_jogo_v2.gd -- --capturas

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
		var pasta := "res://_arquivo_local/relatorios_validacao/novo_jogo_v2"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(pasta + "/%s.png" % nome))
		root.get_texture().get_image().save_png("/tmp/novo-jogo-v2-%s.png" % nome)


func _abrir() -> void:
	if cena != null and is_instance_valid(cena):
		cena.queue_free()
		await acomodar()
	cena = load("res://scenes/novo_jogo/novo_jogo.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()


func _botao(texto: String) -> Button:
	var parcial: Button = null
	for botao in cena.find_children("*", "Button", true, false):
		if botao.text == texto:
			return botao
		if parcial == null and (botao.text.ends_with(texto) or texto in botao.text):
			parcial = botao
	return parcial


func _clicar(texto: String) -> void:
	var botao := _botao(texto)
	if botao == null:
		verificar(false, "botão ausente: " + texto)
		return
	botao.pressed.emit()


func rodar() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	await _abrir()
	verificar(cena._indice == 0, "começa no personagem")
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 0, "nome vazio bloqueia avanço")
	cena.escolhas["personagem"]["nome"] = "   "
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 0, "espaços bloqueiam avanço")
	cena.escolhas["personagem"]["nome"] = "Lia"
	cena._etapa._campo.text = "Lia"
	cena._etapa._mudar_nome("Lia")
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 1, "nome válido avança")
	await captura("02a-pet-cachorros")

	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 1, "pet sem nome bloqueia")
	cena.escolhas["pet"]["nome"] = "Deploy"
	cena._etapa._mudar_nome("Deploy")
	_clicar("Gato")
	await acomodar()
	verificar(cena.escolhas["pet"]["tipo"] == "gato", "troca para gato")
	verificar(cena.escolhas["pet"]["raca"] == "laranja", "primeira raça de gato")
	verificar(cena.escolhas["pet"]["nome"] == "Deploy", "nome preservado")
	await captura("02b-pet-gatos")
	_clicar("Peixe")
	await acomodar()
	verificar(cena.escolhas["pet"]["raca"] == "peixe", "peixe")
	cena.escolhas["pet"]["nome"] = ""
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 1, "peixe sem nome bloqueia")
	cena.escolhas["pet"]["nome"] = "Nemo"
	cena._etapa._mudar_nome("Nemo")
	await captura("02c-pet-peixe")
	_clicar("Sem pet")
	await acomodar()
	verificar(cena.escolhas["pet"].is_empty(), "sem pet")
	verificar(not cena._etapa._vitrine._pet.visible, "sem pet sem textura")
	await captura("02d-sem-pet")
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 2, "sem pet avança sem nome de pet")
	await captura("03-origem")

	_clicar("Personagem")
	await acomodar()
	verificar(cena._indice == 0, "volta ao personagem")
	verificar(cena.escolhas["personagem"]["nome"] == "Lia", "nome do dev preservado")
	verificar(cena.escolhas["pet"].is_empty(), "sem pet preservado")
	cena._mostrar(0)
	await acomodar()
	await captura("01a-personagem-corpo")
	_clicar("Rosto")
	await acomodar()
	await captura("01b-personagem-rosto")
	_clicar("Roupa")
	await acomodar()
	await captura("01c-personagem-roupa")

	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}
	cena._mostrar(1)
	await acomodar()
	verificar(cena._etapa._vitrine._figura.usa_paper() or cena._etapa._vitrine.usa_pose_contato(), "prévia viva")
	cena._etapa._vitrine.repetir_interacao()
	await acomodar()
	cena._etapa._vitrine.cancelar_animacao()
	verificar(not cena._etapa._vitrine.interagindo(), "cancelar animação")

	cena.escolhas["personagem"]["corpo"] = "gordo"
	cena._etapa._atualizar()
	await acomodar()
	verificar(not cena._etapa._vitrine.usa_pose_contato(), "gordo fica no frontal")
	verificar(cena._etapa._vitrine._figura.visible, "figura frontal no fallback")
	cena.escolhas["personagem"]["corpo"] = "medio"

	root.get_node("Settings").reduzir_movimento = true
	cena._etapa._atualizar()
	await acomodar()
	verificar(not cena._etapa._vitrine.interagindo(), "reduzir não anima contato")
	await captura("reduzir-movimento")
	root.get_node("Settings").reduzir_movimento = false

	cena._mostrar(3)
	await acomodar()
	await captura("04-regiao")
	cena.escolhas["origem"] = "autodidata"
	cena.escolhas["regiao_lugar"] = "Paraíba"
	cena._mostrar(4)
	await acomodar()
	await captura("05-confirmar")
	cena._seguinte()
	await acomodar()
	verificar(root.get_node("Game").state != null, "confirmação válida cria partida")
	verificar(root.get_node("Game").state.nome == "Lia", "nome da partida")

	if cena != null and is_instance_valid(cena):
		cena.queue_free()
	print("Novo Jogo V2: %d falhas." % falhas)
	quit(1 if falhas > 0 else 0)
